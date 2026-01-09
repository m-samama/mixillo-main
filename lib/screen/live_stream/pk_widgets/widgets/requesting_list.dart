import 'package:flutter/material.dart';

import 'package:zego_uikit_prebuilt_live_streaming/zego_uikit_prebuilt_live_streaming.dart';

class PKRequestingList extends StatefulWidget {
  final ValueNotifier<Map<String, List<String>>>
      requestingHostsMapRequestIDNotifier;

  const PKRequestingList({
    Key? key,
    required this.requestingHostsMapRequestIDNotifier,
  }) : super(key: key);

  @override
  State<PKRequestingList> createState() => _PKRequestingListState();
}

class _PKRequestingListState extends State<PKRequestingList> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: const Text(
            'Requesting List:',
            style: TextStyle(color: Colors.white),
          ),
        ),
        Container(
          width: 120,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: ValueListenableBuilder<Map<String, List<String>>>(
            valueListenable: widget.requestingHostsMapRequestIDNotifier,
            builder: (context, requestingHostsMapRequestID, _) {
              final uniqueItems = <String>{};
              requestingHostsMapRequestID.values.forEach((list) {
                uniqueItems.addAll(list);
              });
              final invitingHostIDs = uniqueItems.toList();

              return ListView.builder(
                  shrinkWrap: true,
                  itemCount: invitingHostIDs.length,
                  itemBuilder: (context, index) {
                    final hostID = invitingHostIDs.elementAt(index);

                    return ValueListenableBuilder<
                            ZegoLiveStreamingPKBattleState>(
                        valueListenable:
                            ZegoUIKitPrebuiltLiveStreamingController()
                                .pk
                                .stateNotifier,
                        builder: (context, pkState, _) {
                          return ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              // background (button) color
                              foregroundColor:
                                  Colors.white, // foreground (text) color
                            ),
                            onPressed: pkState ==
                                    ZegoLiveStreamingPKBattleState.inPK

                                /// couldn't cancel after in-pk(anyone accepted)
                                ? null
                                : () {
                                    ZegoUIKitPrebuiltLiveStreamingController()
                                        .pk
                                        .cancelRequest(
                                      targetHostIDs: [hostID],
                                    ).then((ret) {
                                      if (ret.error == null) {
                                        final currentMap = Map<String, List<String>>.from(widget.requestingHostsMapRequestIDNotifier.value);
                                        currentMap.forEach((requestID, hostIDs) {
                                          if (hostIDs.contains(hostID)) {
                                            currentMap[requestID]?.removeWhere((requestHostID) => hostID == requestHostID);
                                            if (currentMap[requestID]?.isEmpty ?? false) {
                                              currentMap.remove(requestID);
                                            }
                                          }
                                        });
                                        widget.requestingHostsMapRequestIDNotifier.value = currentMap;
                                      }
                                    });
                                  },
                            child: Text(hostID),
                          );
                        });
                  });
            },
          ),
        ),
      ],
    );
  }
}
