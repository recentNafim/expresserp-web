// Express ERP gateway reference adapter. Run only behind a company-managed
// HTTPS reverse proxy and an independently implemented authorization service.
// It is NOT an open proxy, and does not authenticate users by itself.
import http from 'node:http';

const targets = Object.freeze({
  e102: 'https://e102.ideolive.com:8020',
  e501: 'https://e501.sihirbox.com:8071',
  e502: 'https://e502.sihirbox.com:8072',
  ego: 'https://ego.rflgroupbd.com:8077',
  bpro: 'https://bpro.prangroup.com:8022',
});
const allowedOrigin = process.env.ERP_ALLOWED_ORIGIN;
const policyUrl = process.env.ERP_POLICY_URL;
const policySecret = process.env.ERP_POLICY_SECRET;
if (!allowedOrigin || !policyUrl || !policySecret ||
    new URL(allowedOrigin).origin !== allowedOrigin ||
    new URL(allowedOrigin).protocol !== 'https:' ||
    new URL(allowedOrigin).hostname.endsWith('.github.io')) {
  throw new Error('Configure an approved corporate HTTPS origin and authorization service.');
}
const policy = new URL(policyUrl);
if (!['127.0.0.1', 'localhost', '[::1]'].includes(policy.hostname) ||
    !['http:', 'https:'].includes(policy.protocol) || policy.username || policy.password) {
  throw new Error('Authorization service must be a trusted local endpoint.');
}
const port = Number(process.env.PORT || 8787);
const maxBody = 8 * 1024 * 1024;
const maxResponse = 32 * 1024 * 1024;
const methods = new Set(['GET', 'HEAD', 'POST', 'PUT', 'PATCH', 'DELETE']);
const loginPath = '/ords/rpro/batch/login';

function reply(res, status, message) {
  res.writeHead(status, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ message }));
}

async function readBody(req) {
  const chunks = [];
  let count = 0;
  for await (const chunk of req) {
    count += chunk.length;
    if (count > maxBody) throw Object.assign(new Error('Too large'), { status: 413 });
    chunks.push(chunk);
  }
  return Buffer.concat(chunks);
}

async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('Vary', 'Origin');
  const origin = req.headers.origin;
  // Origin is required on cross-origin and state-changing browser requests.
  if (origin !== allowedOrigin &&
      !(origin === undefined && req.headers['sec-fetch-site'] === 'same-origin' &&
        ['GET', 'HEAD'].includes(req.method))) {
    return reply(res, 403, 'Origin not allowed');
  }
  res.setHeader('Access-Control-Allow-Origin', allowedOrigin);
  res.setHeader('Access-Control-Allow-Credentials', 'true');
  if (req.method === 'OPTIONS') {
    res.setHeader('Access-Control-Allow-Methods', [...methods].join(', '));
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Accept');
    res.writeHead(204);
    return res.end();
  }
  if (!methods.has(req.method)) return reply(res, 405, 'Method not allowed');

  // Require an exact configured upstream alias and an ORDS path.
  // Reject path traversal, encoded separators, and fragments.
  const raw = req.url || '';
  if (!raw.startsWith('/erp-gateway/') || /[%]2f|[%]5c|[%]2e|\\|#/i.test(raw.split('?')[0]) ||
      raw.split('?')[0].split('/').some(p => p === '..' || p === '.')) {
    return reply(res, 400, 'Invalid gateway path');
  }
  const incoming = new URL(raw, 'http://localhost');
  const match = /^\/erp-gateway\/([a-z0-9]+)(\/ords\/[A-Za-z0-9_./~-]+)$/.exec(incoming.pathname);
  if (!match || !Object.hasOwn(targets, match[1])) {
    return reply(res, 404, 'ERP route not found');
  }
  const [, alias, path] = match;
  const target = new URL(targets[alias]);
  target.pathname = path;
  target.search = incoming.search;
  const body = await readBody(req);
  const isLogin = path === loginPath && req.method === 'POST';
  let loginUser;
  if (isLogin) {
    // Reject passwords in external URLs. Adapt the legacy ORDS login on
    // the private upstream only. Migrate ORDS login to JSON before production.
    if (incoming.search || !req.headers['content-type']?.startsWith('application/json')) {
      return reply(res, 400, 'Login requires a JSON body');
    }
    let data;
    try { data = JSON.parse(body.toString('utf8')); } catch {
      return reply(res, 400, 'Invalid login body');
    }
    if (typeof data?.userid !== 'string' || typeof data?.passw !== 'string' ||
        data.userid.length > 256 || data.passw.length > 1024 ||
        !data.userid || !data.passw) {
      return reply(res, 400, 'Invalid login body');
    }
    loginUser = data.userid;
    target.searchParams.set('userid', data.userid);
    target.searchParams.set('passw', data.passw);
  }

  // Mandatory policy decision on every route, including company discovery and
  // login. The company must implement real SSO/session, route + object-level
  // authorization and request validation here. No allow-all policy is supplied.
  // The password is deliberately never sent to the policy service.
  let decision;
  try {
    const checked = await fetch(policy, {
      method: 'POST', redirect: 'error', signal: AbortSignal.timeout(8000),
      headers: {
        'Content-Type': 'application/json',
        Authorization: 'Bearer ' + policySecret,
      },
      body: JSON.stringify({
        sessionCookie: req.headers.cookie || '',
        origin: origin || allowedOrigin,
        company: alias, method: req.method, path,
        query: incoming.searchParams.toString(),
        contentType: req.headers['content-type'] || '',
        ...(isLogin ? { loginUser } : { bodyBase64: body.toString('base64') }),
      }),
    });
    if (checked.status === 200) decision = await checked.json();
  } catch {
    return reply(res, 503, 'Authorization service unavailable');
  }
  if (decision?.allow !== true) return reply(res, 403, 'ERP access denied');

  const headers = { Accept: req.headers.accept || 'application/json' };
  if (!isLogin && req.headers['content-type']) {
    headers['Content-Type'] = req.headers['content-type'];
  }
  // Service credentials, if required, belong to the server, never the browser.
  const upstreamAuthorization = process.env['ERP_UPSTREAM_AUTH_' + alias.toUpperCase()];
  if (upstreamAuthorization) headers.Authorization = upstreamAuthorization;
  const upstream = await fetch(target, {
    method: req.method,
    headers,
    body: !['GET', 'HEAD'].includes(req.method) && !isLogin && body.length ? body : undefined,
    redirect: 'manual',
    signal: AbortSignal.timeout(60000),
  });
  if (upstream.status >= 300 && upstream.status < 400) {
    return reply(res, 502, 'Upstream redirect rejected');
  }
  // Do not forward upstream cookies, redirects, or arbitrary response headers.
  const chunks = [];
  let count = 0;
  if (upstream.body) {
    for await (const chunk of upstream.body) {
      count += chunk.length;
      if (count > maxResponse) return reply(res, 502, 'ERP response too large');
      chunks.push(Buffer.from(chunk));
    }
  }
  res.writeHead(upstream.status, {
    'Content-Type': upstream.headers.get('content-type') || 'application/octet-stream',
  });
  res.end(Buffer.concat(chunks));
}

http.createServer((req, res) => {
  handler(req, res).catch(error => {
    // Avoid logging request URLs or bodies, which may contain staff data.
    if (!res.headersSent) reply(res, error.status || 502, 'ERP gateway request failed');
    else res.destroy();
  });
}).listen(port, '127.0.0.1', () => console.log('ERP gateway listening on loopback'));
