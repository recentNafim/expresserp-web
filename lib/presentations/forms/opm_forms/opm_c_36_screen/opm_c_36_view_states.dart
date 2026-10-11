// part of 'opm_c_36_screen.dart';
//
// extension _OpmC36StateViewExtension on _OpmC36BodyState {
//   Widget _buildSaveBar() {
//     return SafeArea(
//       top: false,
//       child: Container(
//         padding: const EdgeInsets.fromLTRB(
//           12,
//           8,
//           12,
//           10,
//         ),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.10),
//               blurRadius: 10,
//               offset: const Offset(0, -2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             // ==================================================
//             // DISCARD
//             // ==================================================
//
//             Expanded(
//               child: SizedBox(
//                 height: 48,
//                 child: OutlinedButton.icon(
//                   onPressed:
//                   _isSubmitting ? null : _discardAllChanges,
//                   icon: const Icon(
//                     Icons.delete_outline,
//                   ),
//                   label: const Text(
//                     'Discard',
//                     maxLines: 1,
//                     softWrap: false,
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(
//               width: 10,
//             ),
//
//             // ==================================================
//             // SAVE
//             // Only takes required width
//             // ==================================================
//
//             SizedBox(
//               height: 48,
//               child: ElevatedButton.icon(
//                 onPressed:
//                 _isSubmitting ? null : _submitChanges,
//                 style: _blueButtonStyle().copyWith(
//                   padding: const WidgetStatePropertyAll(
//                     EdgeInsets.symmetric(
//                       horizontal: 14,
//                     ),
//                   ),
//                 ),
//                 icon: _isSubmitting
//                     ? const SizedBox(
//                   width: 18,
//                   height: 18,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: Colors.white,
//                   ),
//                 )
//                     : const Icon(
//                   Icons.save_outlined,
//                   color: Colors.white,
//                   size: 20,
//                 ),
//                 label: Text(
//                   _isSubmitting
//                       ? 'Saving...'
//                       : 'Save Changes ($_pendingChangeCount)',
//                   maxLines: 1,
//                   softWrap: false,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w600,
//                     fontSize: 14,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ============================================================
//   // INITIAL VIEW
//   // ============================================================
//
//   Widget _buildInitialView() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return SingleChildScrollView(
//           keyboardDismissBehavior:
//           ScrollViewKeyboardDismissBehavior.onDrag,
//           physics: const ClampingScrollPhysics(),
//           padding: const EdgeInsets.symmetric(
//             horizontal: 24,
//             vertical: 12,
//           ),
//           child: ConstrainedBox(
//             constraints: BoxConstraints(
//               minHeight: constraints.maxHeight > 24
//                   ? constraints.maxHeight - 24
//                   : 0,
//             ),
//             child: Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     Icons.manage_search,
//                     size: 65,
//                     color: Colors.grey.shade400,
//                   ),
//                   const SizedBox(height: 12),
//                   const Text(
//                     'Search Batch',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     'Select Organization and enter Batch No',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 13,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // ============================================================
//   // ERROR VIEW
//   // ============================================================
//
//   Widget _buildErrorView() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return SingleChildScrollView(
//           keyboardDismissBehavior:
//           ScrollViewKeyboardDismissBehavior.onDrag,
//           physics: const ClampingScrollPhysics(),
//           padding: const EdgeInsets.all(24),
//           child: ConstrainedBox(
//             constraints: BoxConstraints(
//               minHeight: constraints.maxHeight > 48
//                   ? constraints.maxHeight - 48
//                   : 0,
//             ),
//             child: Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     Icons.error_outline,
//                     size: 55,
//                     color: Colors.red.shade400,
//                   ),
//                   const SizedBox(height: 12),
//                   Text(
//                     _errorMessage ?? 'Something went wrong',
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 15),
//                   ElevatedButton.icon(
//                     style: _blueButtonStyle(),
//                     onPressed: _loadBatchData,
//                     icon: const Icon(
//                       Icons.refresh,
//                       color: Colors.white,
//                     ),
//                     label: const Text(
//                       'Retry',
//                       style: TextStyle(
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // ============================================================
//   // INFO ITEM
//   // ============================================================
//
//   Widget _buildInfoItem({
//     required String title,
//     required String value,
//     required IconData icon,
//   }) {
//     return Container(
//       padding:
//       const EdgeInsets.symmetric(
//         horizontal:
//         10,
//         vertical:
//         9,
//       ),
//
//       decoration:
//       BoxDecoration(
//         color:
//         Colors.grey.shade50,
//
//         borderRadius:
//         BorderRadius.circular(
//           8,
//         ),
//
//         border:
//         Border.all(
//           color:
//           Colors.grey.shade200,
//         ),
//       ),
//
//       child:
//       Row(
//         children: [
//           Icon(
//             icon,
//             size:
//             17,
//             color:
//             Colors.grey.shade600,
//           ),
//
//           const SizedBox(
//             width:
//             7,
//           ),
//
//           Expanded(
//             child:
//             Column(
//               crossAxisAlignment:
//               CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style:
//                   TextStyle(
//                     fontSize:
//                     10,
//                     color:
//                     Colors.grey.shade600,
//                   ),
//                 ),
//
//                 const SizedBox(
//                   height:
//                   2,
//                 ),
//
//                 Text(
//                   value,
//                   maxLines:
//                   1,
//                   overflow:
//                   TextOverflow.ellipsis,
//                   style:
//                   const TextStyle(
//                     fontSize:
//                     12,
//                     fontWeight:
//                     FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // SMALL TEXT
//   // ============================================================
//
//   Widget _buildSmallText({
//     required String title,
//     required String value,
//   }) {
//     return Column(
//       crossAxisAlignment:
//       CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style:
//           TextStyle(
//             fontSize:
//             10,
//             color:
//             Colors.grey.shade500,
//           ),
//         ),
//
//         const SizedBox(
//           height:
//           3,
//         ),
//
//         Text(
//           value,
//           style:
//           TextStyle(
//             fontSize:
//             11,
//             color:
//             Colors.grey.shade700,
//             fontWeight:
//             FontWeight.w500,
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ============================================================
//   // PENDING BADGE
//   // ============================================================
//
//   Widget _buildPendingBadge(
//       String text,
//       ) {
//     return Container(
//       padding:
//       const EdgeInsets.symmetric(
//         horizontal:
//         7,
//         vertical:
//         3,
//       ),
//
//       decoration:
//       BoxDecoration(
//         color:
//         _primaryColor.withOpacity(
//           0.08,
//         ),
//
//         borderRadius:
//         BorderRadius.circular(
//           20,
//         ),
//       ),
//
//       child:
//       Text(
//         text,
//
//         style:
//         const TextStyle(
//           fontSize:
//           10,
//           fontWeight:
//           FontWeight.w600,
//           color:
//           _primaryColor,
//         ),
//       ),
//     );
//   }
//
// }



part of 'opm_c_36_screen.dart';

extension _OpmC36StateViewExtension on _OpmC36BodyState {
  Widget _buildSaveBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          12,
          8,
          12,
          10,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            // ==================================================
            // DISCARD
            // ==================================================

            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed:
                  _isSubmitting ? null : _discardAllChanges,
                  icon: const Icon(
                    Icons.delete_outline,
                  ),
                  label: const Text(
                    'Discard',
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
            ),

            const SizedBox(
              width: 10,
            ),

            // ==================================================
            // SAVE
            // Only takes required width
            // ==================================================

            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed:
                _isSubmitting ? null : _submitChanges,
                style: _blueButtonStyle().copyWith(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(
                      horizontal: 14,
                    ),
                  ),
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(
                  Icons.save_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                label: Text(
                  _isSubmitting
                      ? 'Saving...'
                      : 'Save Changes ($_pendingChangeCount)',
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // INITIAL VIEW
  // ============================================================

  Widget _buildInitialView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 24
                  ? constraints.maxHeight - 24
                  : 0,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.manage_search,
                    size: 65,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Search Batch',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select Organization and enter Batch No',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // ERROR VIEW
  // ============================================================

  Widget _buildErrorView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 48
                  ? constraints.maxHeight - 48
                  : 0,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 55,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage ?? 'Something went wrong',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    style: _blueButtonStyle(),
                    onPressed: _loadBatchData,
                    icon: const Icon(
                      Icons.refresh,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Retry',
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // INFO ITEM
  // ============================================================

  Widget _buildInfoItem({
    required String title,
    required String value,
    required IconData icon,
    bool warning = false,
  }) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal:
        10,
        vertical:
        9,
      ),

      decoration:
      BoxDecoration(
        color: warning
            ? Colors.yellow.shade200
            : Colors.grey.shade50,

        borderRadius:
        BorderRadius.circular(
          8,
        ),

        border:
        Border.all(
          color: warning
              ? Colors.amber.shade600
              : Colors.grey.shade200,
        ),
      ),

      child:
      Row(
        children: [
          Icon(
            icon,
            size:
            17,
            color: warning
                ? Colors.amber.shade900
                : Colors.grey.shade600,
          ),

          const SizedBox(
            width:
            7,
          ),

          Expanded(
            child:
            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                  TextStyle(
                    fontSize:
                    10,
                    color: warning
                        ? Colors.amber.shade900
                        : Colors.grey.shade600,
                  ),
                ),

                const SizedBox(
                  height:
                  2,
                ),

                Text(
                  value,
                  maxLines:
                  1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: warning ? Colors.amber.shade900 : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SMALL TEXT
  // ============================================================

  Widget _buildSmallText({
    required String title,
    required String value,
  }) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
          TextStyle(
            fontSize:
            10,
            color:
            Colors.grey.shade500,
          ),
        ),

        const SizedBox(
          height:
          3,
        ),

        Text(
          value,
          style:
          TextStyle(
            fontSize:
            11,
            color:
            Colors.grey.shade700,
            fontWeight:
            FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // PENDING BADGE
  // ============================================================

  Widget _buildPendingBadge(
      String text,
      ) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal:
        7,
        vertical:
        3,
      ),

      decoration:
      BoxDecoration(
        color:
        _primaryColor.withOpacity(
          0.08,
        ),

        borderRadius:
        BorderRadius.circular(
          20,
        ),
      ),

      child:
      Text(
        text,

        style:
        const TextStyle(
          fontSize:
          10,
          fontWeight:
          FontWeight.w600,
          color:
          _primaryColor,
        ),
      ),
    );
  }

}

