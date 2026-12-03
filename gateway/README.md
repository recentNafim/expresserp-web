# Company-managed ERP Web gateway (development scaffold)

This branch is based on feature/web-adaptive. Native startup is unchanged.
Web package:http requests to the configured HTTPS ORDS hosts are rewritten
to /erp-gateway/<company-alias>/ords/... through a client zone established
before Flutter bindings. Unknown ORDS origins fail closed. Service
credentials from browser request headers are not forwarded.

## Required before deployment

- Company approval and an HTTPS virtual host that is reachable from intended
  browsers without direct local-network requests, with a valid trusted
  certificate. The gateway host must reach the allowlisted upstream servers.
- Implement and review a corporate SSO/session and authorization policy service.
  It must authenticate the session and authorize every company, endpoint,
  method and relevant object/organization/user ID using trusted server-side
  information; validate body/query data as well. A successful policy decision
  returns {"allow":true}. Everything else is denied. Never return allow for
  every request, including login/company discovery. This service is not
  implemented in this scaffold.
- Use approved test accounts and data only until all API authorization checks,
  TLS, rate limits, audit controls, session/CSRF protections and request
  validation are verified. Do not expose this gateway or production HRIS
  passwords through GitHub Pages. The adapter rejects github.io origins.
- Remove embedded service credentials from existing source, rotate previously
  exposed credentials, and migrate legacy ORDS login away from password-in-query.
  The browser adapter sends the login password in JSON; the private legacy
  ORDS request still uses query parameters. Upstream log redaction is required.
- Check all non-package:http clients, native plugins, images and external
  integrations separately. Only known HTTPS ORDS targets are handled here;
  additional company hosts/ports must be reviewed and explicitly configured.

## Corporate server configuration

Node.js 22+; no npm dependencies.

Set ERP_ALLOWED_ORIGIN to the actual approved HTTPS application origin.
Set ERP_POLICY_URL to the local authorization service URL and ERP_POLICY_SECRET
to its server-only secret. Configure optional ERP_UPSTREAM_AUTH_<ALIAS> values
server-side if needed. Do not commit environment variables or credentials.

Run node gateway/server.mjs as a managed service behind the company's HTTPS
reverse proxy. It listens on 127.0.0.1:8787 by default.
Use nginx.example.conf only as a starting point for the existing authenticated
virtual host; it does not configure SSO or TLS by itself.

Build the app for that same corporate origin:

    flutter pub get
    flutter test test/erp_gateway_client_test.dart
    flutter build web --release

Copy build/web contents to the authorized host. The client defaults to the
current HTTPS origin. ERP_GATEWAY_ORIGIN can be passed using --dart-define for
a separately configured approved origin, but cross-origin sessions and CORS
must be tested. The public GitHub Pages site is not a supported production
deployment; a secure corporate host is required.

This is a code scaffold, not an operational gateway or tested production system.
No real authorization service, server access, credentials, or live deployment
were available. Flutter compilation and end-to-end testing remain required.
