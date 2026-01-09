import 'package:flutter/material.dart';

class PKRequestingID extends StatefulWidget {
  final ValueNotifier<String> requestIDNotifier;

  const PKRequestingID({
    Key? key,
    required this.requestIDNotifier,
  }) : super(key: key);

  @override
  State<PKRequestingID> createState() => _PKRequestingIDState();
}

class _PKRequestingIDState extends State<PKRequestingID> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: widget.requestIDNotifier,
      builder: (context, requestID, _) {
        return requestID.isNotEmpty
            ? Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Text(
                  'Request ID: $requestID',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              )
            : Container();
      },
    );
  }
}
