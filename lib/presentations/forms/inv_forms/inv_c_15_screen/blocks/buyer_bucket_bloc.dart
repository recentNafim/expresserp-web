//
//
//
// import 'dart:convert';
//
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import '../models/buyer_bucket_item.dart';
//
// abstract class BuyerBucketEvent {}
//
//
// class BuyerBucketService {
//   static const String _url =
//       'https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/Buyer_Bucket_Order';
//
//   Future<List<BuyerBucketItem>> fetchItems(String searchText) async {
//     final uri = Uri.parse(_url).replace(
//       queryParameters: {
//         'l_search_text': searchText,
//       },
//     );
//
//     final resp = await http.get(
//       uri,
//       headers: const {
//         "Accept": "application/json",
//         "Content-Type": "application/json",
//       },
//     ).timeout(const Duration(seconds: 60));
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("Buyer_Bucket_Order failed: HTTP ${resp.statusCode}");
//     }
//
//     final body = resp.body.trim();
//     if (body.startsWith('<')) {
//       throw Exception("Buyer_Bucket_Order returned HTML (ORDS error page).");
//     }
//
//     final decoded = jsonDecode(body);
//     List<dynamic> rows = [];
//
//     if (decoded is Map && decoded['user_data'] is List) {
//       rows = decoded['user_data'];
//     } else if (decoded is List) {
//       rows = decoded;
//     }
//
//     return rows
//         .whereType<Map>()
//         .map((e) => BuyerBucketItem.fromJson(e.cast<String, dynamic>()))
//         .where((e) => e.itemCode.isNotEmpty || e.description.isNotEmpty)
//         .toList();
//   }
// }
//
// class BuyerBucketFetch extends BuyerBucketEvent {
//   final String searchText;
//   BuyerBucketFetch({required this.searchText});
// }
//
// class BuyerBucketSelect extends BuyerBucketEvent {
//   final BuyerBucketItem? item;
//   BuyerBucketSelect({required this.item});
// }
//
// class BuyerBucketClear extends BuyerBucketEvent {}
//
// class BuyerBucketState {
//   final bool isLoading;
//   final bool isSuccess;
//   final String? error;
//   final List<BuyerBucketItem> items;
//   final BuyerBucketItem? selected;
//   final String lastSearch;
//
//   const BuyerBucketState({
//     this.isLoading = false,
//     this.isSuccess = false,
//     this.error,
//     this.items = const [],
//     this.selected,
//     this.lastSearch = '',
//   });
//
//   BuyerBucketState copyWith({
//     bool? isLoading,
//     bool? isSuccess,
//     String? error,
//     List<BuyerBucketItem>? items,
//     BuyerBucketItem? selected,
//     String? lastSearch,
//     bool clearError = false,
//     bool clearSelected = false,
//   }) {
//     return BuyerBucketState(
//       isLoading: isLoading ?? this.isLoading,
//       isSuccess: isSuccess ?? this.isSuccess,
//       error: clearError ? null : (error ?? this.error),
//       items: items ?? this.items,
//       selected: clearSelected ? null : (selected ?? this.selected),
//       lastSearch: lastSearch ?? this.lastSearch,
//     );
//   }
// }
//
// // class BuyerBucketBloc extends Bloc<BuyerBucketEvent, BuyerBucketState> {
// //   final BuyerBucketService service;
// //
// //   BuyerBucketBloc(this.service) : super(const BuyerBucketState()) {
// //     on<BuyerBucketFetch>(_onFetch);
// //     on<BuyerBucketSelect>(_onSelect);
// //     on<BuyerBucketClear>(_onClear);
// //   }
// //
// //   Future<void> _onFetch(
// //       BuyerBucketFetch event,
// //       Emitter<BuyerBucketState> emit,
// //       ) async {
// //     emit(state.copyWith(
// //       isLoading: true,
// //       isSuccess: false,
// //       clearError: true,
// //       lastSearch: event.searchText,
// //     ));
// //
// //     try {
// //       final list = await service.fetchItems(event.searchText);
// //       emit(state.copyWith(
// //         isLoading: false,
// //         isSuccess: true,
// //         items: list,
// //       ));
// //     } catch (e) {
// //       emit(state.copyWith(
// //         isLoading: false,
// //         isSuccess: false,
// //         error: e.toString(),
// //         items: const [],
// //         clearSelected: true,
// //       ));
// //     }
// //   }
// //
// //   void _onSelect(BuyerBucketSelect event, Emitter<BuyerBucketState> emit) {
// //     emit(state.copyWith(selected: event.item));
// //   }
// //
// //   void _onClear(BuyerBucketClear event, Emitter<BuyerBucketState> emit) {
// //     emit(const BuyerBucketState());
// //   }
// // }
//
//
//
//
// class BuyerBucketBloc extends Bloc<BuyerBucketEvent, BuyerBucketState> {
//   final BuyerBucketService service;
//
//   /// latest request tracking
//   int _activeRequestId = 0;
//
//   BuyerBucketBloc(this.service) : super(const BuyerBucketState()) {
//     on<BuyerBucketFetch>(_onFetch);
//     on<BuyerBucketSelect>(_onSelect);
//     on<BuyerBucketClear>(_onClear);
//   }
//
//   Future<void> _onFetch(
//       BuyerBucketFetch event,
//       Emitter<BuyerBucketState> emit,
//       ) async {
//     final keyword = event.searchText.trim();
//
//     if (keyword.isEmpty) {
//       _activeRequestId++;
//       emit(const BuyerBucketState());
//       return;
//     }
//
//     final int requestId = ++_activeRequestId;
//
//     emit(state.copyWith(
//       isLoading: true,
//       isSuccess: false,
//       clearError: true,
//       lastSearch: keyword,
//       items: const [],
//     ));
//
//     try {
//       final list = await service.fetchItems(keyword);
//
//       /// Ignore stale/old response
//       if (requestId != _activeRequestId) return;
//
//       emit(state.copyWith(
//         isLoading: false,
//         isSuccess: true,
//         items: list,
//         lastSearch: keyword,
//       ));
//     } catch (e) {
//       /// Ignore stale/old response
//       if (requestId != _activeRequestId) return;
//
//       emit(state.copyWith(
//         isLoading: false,
//         isSuccess: false,
//         error: e.toString(),
//         items: const [],
//         clearSelected: true,
//         lastSearch: keyword,
//       ));
//     }
//   }
//
//   void _onSelect(BuyerBucketSelect event, Emitter<BuyerBucketState> emit) {
//     emit(state.copyWith(selected: event.item));
//   }
//
//   void _onClear(BuyerBucketClear event, Emitter<BuyerBucketState> emit) {
//     /// invalidate any pending request
//     _activeRequestId++;
//     emit(const BuyerBucketState());
//   }
// }





import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';

import '../models/buyer_bucket_item.dart';

// =======================
// Events
// =======================

abstract class BuyerBucketEvent {}

class BuyerBucketFetch extends BuyerBucketEvent {
  final String searchText;

  BuyerBucketFetch({required this.searchText});
}

class BuyerBucketSelect extends BuyerBucketEvent {
  final BuyerBucketItem? item;

  BuyerBucketSelect({required this.item});
}

class BuyerBucketClear extends BuyerBucketEvent {}

// =======================
// API Service
// =======================

class BuyerBucketService {
  static const String _apiPath =
      '/ords/rpro/Display_Room2/Buyer_Bucket_Order';

  // Get dynamically selected company base URL.
  String get _baseUrl {
    final config = getService<AppConfig>();

    final baseUrl = config.baseUrl
        .trim()
        .replaceFirst(RegExp(r'/+$'), '');

    if (baseUrl.isEmpty) {
      throw Exception('Company base URL is empty');
    }

    return baseUrl;
  }

  Uri _buildUri(String searchText) {
    final url = '$_baseUrl$_apiPath';

    return Uri.parse(url).replace(
      queryParameters: {
        'l_search_text': searchText,
      },
    );
  }

  Future<List<BuyerBucketItem>> fetchItems(
      String searchText,
      ) async {
    final uri = _buildUri(searchText.trim());

    try {
      final resp = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 60));

      if (resp.statusCode < 200 ||
          resp.statusCode >= 300) {
        throw Exception(
          'Buyer_Bucket_Order failed: '
              'HTTP ${resp.statusCode}',
        );
      }

      final body = resp.body.trim();

      if (body.startsWith('<')) {
        throw Exception(
          'Buyer_Bucket_Order returned HTML '
              '(ORDS error page).',
        );
      }

      final decoded = jsonDecode(body);

      List<dynamic> rows = [];

      if (decoded is Map &&
          decoded['user_data'] is List) {
        rows = decoded['user_data'];
      } else if (decoded is List) {
        rows = decoded;
      }

      return rows
          .whereType<Map>()
          .map(
            (e) => BuyerBucketItem.fromJson(
          e.cast<String, dynamic>(),
        ),
      )
          .where(
            (e) =>
        e.itemCode.isNotEmpty ||
            e.description.isNotEmpty,
      )
          .toList();
    } catch (e) {
      throw Exception(
        'Buyer Bucket API Error: $e',
      );
    }
  }
}

// =======================
// State
// =======================

class BuyerBucketState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;
  final List<BuyerBucketItem> items;
  final BuyerBucketItem? selected;
  final String lastSearch;

  const BuyerBucketState({
    this.isLoading = false,
    this.isSuccess = false,
    this.error,
    this.items = const [],
    this.selected,
    this.lastSearch = '',
  });

  BuyerBucketState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? error,
    List<BuyerBucketItem>? items,
    BuyerBucketItem? selected,
    String? lastSearch,
    bool clearError = false,
    bool clearSelected = false,
  }) {
    return BuyerBucketState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: clearError ? null : (error ?? this.error),
      items: items ?? this.items,
      selected: clearSelected
          ? null
          : (selected ?? this.selected),
      lastSearch: lastSearch ?? this.lastSearch,
    );
  }
}

// =======================
// BLoC
// =======================

class BuyerBucketBloc
    extends Bloc<BuyerBucketEvent, BuyerBucketState> {
  final BuyerBucketService service;

  // Latest request tracking
  int _activeRequestId = 0;

  BuyerBucketBloc(this.service)
      : super(const BuyerBucketState()) {
    on<BuyerBucketFetch>(_onFetch);
    on<BuyerBucketSelect>(_onSelect);
    on<BuyerBucketClear>(_onClear);
  }

  Future<void> _onFetch(
      BuyerBucketFetch event,
      Emitter<BuyerBucketState> emit,
      ) async {
    final keyword = event.searchText.trim();

    if (keyword.isEmpty) {
      _activeRequestId++;
      emit(const BuyerBucketState());
      return;
    }

    final int requestId = ++_activeRequestId;

    emit(
      state.copyWith(
        isLoading: true,
        isSuccess: false,
        clearError: true,
        lastSearch: keyword,
        items: const [],
      ),
    );

    try {
      final list = await service.fetchItems(keyword);

      // Ignore stale responses.
      if (requestId != _activeRequestId ||
          emit.isDone) {
        return;
      }

      emit(
        state.copyWith(
          isLoading: false,
          isSuccess: true,
          items: list,
          lastSearch: keyword,
        ),
      );
    } catch (e) {
      // Ignore stale responses.
      if (requestId != _activeRequestId ||
          emit.isDone) {
        return;
      }

      emit(
        state.copyWith(
          isLoading: false,
          isSuccess: false,
          error: e.toString(),
          items: const [],
          clearSelected: true,
          lastSearch: keyword,
        ),
      );
    }
  }

  void _onSelect(
      BuyerBucketSelect event,
      Emitter<BuyerBucketState> emit,
      ) {
    emit(
      state.copyWith(
        selected: event.item,
      ),
    );
  }

  void _onClear(
      BuyerBucketClear event,
      Emitter<BuyerBucketState> emit,
      ) {
    // Invalidate pending requests.
    _activeRequestId++;

    emit(const BuyerBucketState());
  }
}
