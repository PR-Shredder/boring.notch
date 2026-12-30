import ServiceManagement
import Foundation
let s = SMAppService.mainApp
print("before", s.status.rawValue)
do { try LaunchAtLoginToggle.register(); print("registered") } catch { print("error", error) }
print("after", s.status.rawValue, "(1 = enabled, 2 = needs approval)")
if CommandLine.arguments.contains("off") { do { try s.unregister() } catch { print(error) }; print("off", s.status.rawValue) }
