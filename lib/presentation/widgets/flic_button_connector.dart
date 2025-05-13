import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flic_button/flic_button.dart';
import 'package:saferyes/service/flic_button_manager.dart';

class FlicButtonConnector extends StatefulWidget {
  const FlicButtonConnector({super.key});

  @override
  State<FlicButtonConnector> createState() => _FlicButtonConnectorState();
}

class _FlicButtonConnectorState extends State<FlicButtonConnector> {
  @override
  void initState() {
    super.initState();
    final manager = Provider.of<FlicButtonManager>(context, listen: false);
    if (!manager.isInitialized) {
      manager.initialize();
      manager.navigateTo = (route) {
        Navigator.of(context).pushNamed(route);
      };
      manager.getButtons();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FlicButtonManager>(
      builder: (context, manager, child) {
        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Safer Yes! Buttons',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: manager.startStopScanning,
                  child: Text(manager.isScanning ? 'Stop Scanning' : 'Scan for Buttons'),
                ),
                const SizedBox(height: 10),
                if (manager.buttonsFound.isEmpty)
                  const Text('No buttons found yet.')
                else  
                  ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: manager.buttonsFound.values.map((button) {
                      return ListTile(
                        leading: const Icon(Icons.radio_button_on),
                        title: Text('SaferYes! @${button.buttonAddr}'),
                        subtitle: Text('Battery: ${button.battPercentage}%\nName: ${button.name}'),
                        trailing: ElevatedButton(
                          onPressed: () => manager.connectDisconnectButton(button),
                          child: Text(button.connectionState == Flic2ButtonConnectionState.disconnected
                              ? 'Connect'
                              : 'Disconnect'),
                        ),
                      );
                    }).toList(),
                  ),
                if (manager.lastClick != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      'Last click: ${manager.lastClick!.isSingleClick ? 'Single Click' : manager.lastClick!.isHold ? 'Hold' : 'Other'}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
