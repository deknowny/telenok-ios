import Foundation
import TelenokCallRelay

// The app's calls relay tunnel as a process (stand tests): prints `local 127.0.0.1:<port> -> <dest>` per
// destination, then runs until killed. With `probe` as the first argument: the mode Auto UDP probe.
let args = Array(CommandLine.arguments.dropFirst())
if args.first == "probe" {
    let reachable = telenokCallRelayProbe(destinations: Array(args.dropFirst()), timeout: 1.2)
    print(reachable ? "udp reachable" : "udp blocked")
    exit(0)
}
guard args.count >= 3, let url = URL(string: args[0]), let token = try? String(contentsOfFile: args[1], encoding: .utf8) else {
    FileHandle.standardError.write("usage: telenok_call_relay_cli <ws url> <token file> <dest ip:port>...\n".data(using: .utf8)!)
    exit(2)
}
let destinations = Array(args.dropFirst(2))
guard let tunnel = TelenokCallRelayTunnel(destinations: destinations, log: { line in
    FileHandle.standardError.write((line + "\n").data(using: .utf8)!)
}) else {
    exit(1)
}
for destination in destinations {
    print("local 127.0.0.1:\(tunnel.localPorts[destination] ?? 0) -> \(destination)")
}
fflush(stdout)
tunnel.connect(grant: TelenokCallRelayGrant(url: url, token: token.trimmingCharacters(in: .whitespacesAndNewlines)))
signal(SIGTERM) { _ in exit(0) }
signal(SIGINT) { _ in exit(0) }
dispatchMain()
