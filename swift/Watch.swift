import Foundation

// Event names adapted from Pets. See app/THIRD_PARTY.txt
func classify(_ data:Data)->Int? {
 guard let s = (try? JSONSerialization.jsonObject(with:data)) as? [String:Any] else{return nil}
 let status=s["status"] as? String
 if status=="ERROR" {return 5}
 if let name=(s["tool_calls"] as? [[String:Any]])?.first?["name"] as? String {
  if name=="ask_question"{return 6}
  return ["view","read","list","grep","find","search"].contains(where:name.hasPrefix) ? 8 : 7
 }
 switch s["type"] as? String {
 case "USER_INPUT":return 8
 case "PLANNER_RESPONSE":return status=="DONE" ? 4 : 8
 default:return nil
 }
}

final class Watch {
 let root:URL
 private var offsets=[String:(UInt64,UInt64)]()
 private var initial=true
 init(_ root:URL){self.root=root.resolvingSymlinksInPath()}
 func poll()->(Bool,Int?) {
  let fm=FileManager.default
  guard let names=try? fm.contentsOfDirectory(atPath:root.path) else{return(false,nil)}
  var latest=Date.distantPast, result:Int?, found=false
  for name in names {
   let file=root.appendingPathComponent(name+"/.system_generated/logs/transcript.jsonl")
   guard let attrs=try? fm.attributesOfItem(atPath:file.path),attrs[.type] as? FileAttributeType == .typeRegular,
    let length=attrs[.size] as? UInt64,let inode=attrs[.systemFileNumber] as? UInt64,
    let date=attrs[.modificationDate] as? Date,file.resolvingSymlinksInPath().path==file.path else{continue}
   found=true
   if initial {offsets[name]=(inode,length);continue}
   let old=offsets[name]
   var pos=old?.0==inode && (old?.1 ?? 0)<=length ? old!.1 : 0
   if pos==length {continue}
   let cut=length-pos>1048576
   if cut {pos=length-1048576}
   guard let h=try? FileHandle(forReadingFrom:file) else{continue}
   defer{try? h.close()}
   do {
    try h.seek(toOffset:pos)
    guard let d=try h.read(upToCount:Int(length-pos)),let end=d.lastIndex(of:10) else{continue}
    offsets[name]=(inode,pos+UInt64(end+1))
    if date<latest {continue}
    for line in d[..<end].split(separator:10).dropFirst(cut ? 1:0).reversed(){
     if let row=classify(Data(line)){latest=date;result=row;break}
    }
   }catch{continue}
  }
  initial=false
  return(found,result)
 }
}
