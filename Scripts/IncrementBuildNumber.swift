import Darwin
import Foundation

func incrementBuildNumber() throws {
  let environment = ProcessInfo.processInfo.environment
guard let buildDirectory = environment["TARGET_BUILD_DIR"],
  let plistPath = environment["INFOPLIST_PATH"]
else { fatalError("Missing Xcode build settings") }
let directory = FileManager.default.homeDirectoryForCurrentUser
  .appendingPathComponent("Library/Application Support/Mixtape", isDirectory: true)
try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
let lockPath = directory.appendingPathComponent("build-number.lock").path
let lock = open(lockPath, O_CREAT | O_RDWR, S_IRUSR | S_IWUSR)
guard lock >= 0, flock(lock, LOCK_EX) == 0 else { fatalError("Cannot lock build counter") }
defer { flock(lock, LOCK_UN); close(lock) }
let counter = directory.appendingPathComponent("build-number")
let previous = (try? String(contentsOf: counter, encoding: .utf8))
  .flatMap { Int($0.trimmingCharacters(in: .whitespacesAndNewlines)) } ?? 0
let next = previous + 1
let plist = URL(fileURLWithPath: buildDirectory).appendingPathComponent(plistPath)
let data = try Data(contentsOf: plist)
var format = PropertyListSerialization.PropertyListFormat.xml
guard var values = try PropertyListSerialization.propertyList(from: data, options: [], format: &format)
  as? [String: Any] else { fatalError("Invalid built Info.plist") }
values["CFBundleVersion"] = String(next)
let updated = try PropertyListSerialization.data(fromPropertyList: values, format: format, options: 0)
try updated.write(to: plist, options: .atomic)
try String(next).write(to: counter, atomically: true, encoding: .utf8)
print("Mixtape build number: \(next)")
}

try incrementBuildNumber()
