import Foundation

struct Failure: Error { let message: String }
let env = ProcessInfo.processInfo.environment
func require(_ key: String) throws -> String {
  guard let value = env[key], !value.isEmpty else { throw Failure(message: "Missing \(key)") }
  return value
}
func command(_ executable: String, _ arguments: [String]) throws -> Data {
  let process = Process()
  process.executableURL = URL(fileURLWithPath: executable)
  process.arguments = arguments
  let output = Pipe()
  process.standardOutput = output
  process.standardError = FileHandle.standardError
  try process.run()
  let data = output.fileHandleForReading.readDataToEndOfFile()
  process.waitUntilExit()
  guard process.terminationStatus == 0 else { throw Failure(message: "Command failed: \(executable)") }
  return data
}
func api(_ args: [String]) throws -> Any {
  try JSONSerialization.jsonObject(with: command("/usr/bin/env", ["gh", "api"] + args))
}
func object(_ value: Any) throws -> [String: Any] {
  guard let result = value as? [String: Any] else { throw Failure(message: "Unexpected API response") }
  return result
}
func string(_ value: Any?) throws -> String {
  guard let value = value as? String else { throw Failure(message: "Missing API value") }
  return value
}

do {
  let event = try object(JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: require("GITHUB_EVENT_PATH")))))
  let issue = try object(event["issue"] as Any)
  let comment = try object(event["comment"] as Any)
  let author = try object(comment["user"] as Any)
  let actor = try string(author["login"])
  guard let number = issue["number"] as? Int else { throw Failure(message: "Missing PR number") }
  let repository = try require("GITHUB_REPOSITORY")
  let pull = try object(api(["repos/\(repository)/pulls/\(number)"]))
  guard try string(pull["state"]) == "open" else { throw Failure(message: "PR is closed") }
  let prAuthor = try string(try object(pull["user"] as Any)["login"])
  let sha = try string(try object(pull["head"] as Any)["sha"])
  guard sha.range(of: "^[0-9a-f]{40}$", options: .regularExpression) != nil else {
    throw Failure(message: "Invalid PR revision")
  }
  // A missing collaborator permission (404) fails closed, except for the PR author.
  let permission: String
  if let data = try? command("/usr/bin/env", ["gh", "api", "repos/\(repository)/collaborators/\(actor)/permission"]),
    let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
    permission = json["permission"] as? String ?? "none"
  } else { permission = "none" }
  let maintainer = ["admin", "maintain"].contains(permission)
  guard actor == prAuthor || maintainer else { throw Failure(message: "Only the PR author or a maintainer can request CI") }
  let marker = "<!-- mixtape-ci-author:\(sha) -->"
  if !maintainer {
    // Paginate all comments. The durable marker is written before dispatch, so retries fail closed.
    let pages = try api(["--paginate", "--slurp", "repos/\(repository)/issues/\(number)/comments?per_page=100"])
    guard let arrays = pages as? [[[String: Any]]] else { throw Failure(message: "Cannot inspect request history") }
    let alreadyUsed = arrays.flatMap { $0 }.contains { item in
      let login = (item["user"] as? [String: Any])?["login"] as? String
      return login == "github-actions[bot]" && (item["body"] as? String)?.contains(marker) == true
    }
    guard !alreadyUsed else { throw Failure(message: "Author already requested CI for this commit") }
    _ = try api(["--method", "POST", "repos/\(repository)/issues/\(number)/comments", "-f", "body=\(marker)\nCI requested for `\(sha)`. If dispatch fails, a maintainer can retry."])
  }
  let token = try require("CIRCLE_TOKEN")
  let payload: [String: Any] = ["branch": "main", "parameters": ["pr_number": number, "pr_sha": sha, "requested_pr": true]]
  let body = try JSONSerialization.data(withJSONObject: payload)
  var request = URLRequest(url: URL(string: "https://circleci.com/api/v2/project/gh/\(repository)/pipeline")!)
  request.httpMethod = "POST"
  request.setValue(token, forHTTPHeaderField: "Circle-Token")
  request.setValue("application/json", forHTTPHeaderField: "Content-Type")
  request.httpBody = body
  let done = DispatchSemaphore(value: 0)
  var succeeded = false
  URLSession.shared.dataTask(with: request) { _, response, error in
    if let status = (response as? HTTPURLResponse)?.statusCode, (200..<300).contains(status), error == nil { succeeded = true }
    done.signal()
  }.resume()
  done.wait()
  guard succeeded else { throw Failure(message: "CircleCI dispatch failed; ask a maintainer to retry") }
  print("CircleCI requested for PR #\(number), commit \(sha)")
} catch {
  fputs("CI request failed: \(error)\n", stderr)
  exit(1)
}
