import Foundation
@main struct Test {
 static func main() throws {
  let fm=FileManager.default
  let root=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  let dir=root.appendingPathComponent("sample/.system_generated/logs")
  try fm.createDirectory(at:dir,withIntermediateDirectories:true)
  defer{try? fm.removeItem(at:root)}
  let file=dir.appendingPathComponent("transcript.jsonl")
  try Data("{\"status\":\"ERROR\"}\n".utf8).write(to:file)
  let w=Watch(root)
  precondition(w.poll().1==nil)
  let f=try FileHandle(forWritingTo:file)
  defer{try? f.close()}
  try f.seekToEnd()
  for (line,expected) in [("{\"type\":\"USER_",0),("INPUT\"}\n",8),("{\"tool_calls\":[{\"name\":\"read_resource\"}]}\n",8),("{\"tool_calls\":[{\"name\":\"write_to_file\"}]}\n",7),("{\"tool_calls\":[{\"name\":\"ask_question\"}]}\n",6),("{\"type\":\"PLANNER_RESPONSE\",\"status\":\"DONE\"}\n",4),("{\"status\":\"ERROR\"}\n",5)] {
   try f.write(contentsOf:Data(line.utf8))
   precondition((w.poll().1 ?? 0)==expected)
   precondition(w.poll().1==nil)
  }
  print("All synthetic event tests passed")
 }
}
