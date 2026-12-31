import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
    var launched = false;

    static func main() {
        // `filidesk --mcp` serves an MCP client over stdio until it exits.
        // Started after AppKit, it would register as FiliDesk with Launch
        // Services without handling events, and Finder could not open FiliDesk.
        if CommandLine.arguments.dropFirst().elementsEqual(["--mcp"]) {
            filidesk_core_main()
        }
        exit(NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv))
    }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
      dummy_method_to_enforce_bundling()
    // https://github.com/leanflutter/window_manager/issues/214
    return false
  }
    
    override func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool {
        if (launched) {
            handle_applicationShouldOpenUntitledFile();
        }
        return true
    }
    
    override func applicationDidFinishLaunching(_ aNotification: Notification) {
        launched = true;
        NSApplication.shared.activate(ignoringOtherApps: true);
    }
}
