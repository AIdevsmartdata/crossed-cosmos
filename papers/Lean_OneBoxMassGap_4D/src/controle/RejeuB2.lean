import Lean.CoreM
import Lean.Replay

/-!
B2. Reuse the private project replay routine for the 61 local files
and the five public-construction additions. Use Lean.Environment.replay once.
The argument before -- is the list of prebuilt imports. The arguments
after -- identify all single-part project .olean files in this job.
Only Lean code is used. This is not a second kernel.
-/
set_option autoImplicit false
open Lean

unsafe def main (args : List String) : IO Unit := do
  initSearchPath (← findSysroot)
  let ext := args.takeWhile (· != "--")
  let files := (args.drop ext.length).drop 1
  unless files.length == 66 && files.eraseDups.length == 66 &&
      files.contains "B2Conclusion" && files.contains "B2Temoin" &&
      ext.contains "Construction" && ext.contains "YM.Examples.SU2" do
    throw <| IO.userError "incorrect B2 module list"
  let imports : Array Import := ext.toArray.map fun s => { module := s.toName }
  let (_, s) ← importModulesCore imports |>.run
  let base ← finalizeImport s imports {} 0 false false (isModule := true)
  let mut fresh : Std.HashMap Name ConstantInfo := {}
  let mut excluded := 0
  let mut repeated := 0
  let mut additional := 0
  let mut count := 0
  for f in files do
    let name := f.toName
    let obj ← findOLean name
    let server := OLeanLevel.server.adjustFileName obj
    let priv := OLeanLevel.private.adjustFileName obj
    if (← server.pathExists) || (← priv.pathExists) then
      throw <| IO.userError s!"unexpected multipart object {obj}"
    let parts ← readModuleDataParts #[obj]
    if h : parts.size = 0 then throw <| IO.userError s!"missing module data {obj}" else
    let data := parts[0].1
    unless data.constNames.size == data.constants.size do
      throw <| IO.userError s!"inconsistent constant tables {obj}"
    IO.println s!"collect {name} {data.constants.size}"
    for key in data.constNames, ci in data.constants do
      unless key == ci.name do
        throw <| IO.userError s!"unexpected name at {name}: {key}"
      count := count + 1
      if let .axiomInfo _ := ci then
        throw <| IO.userError s!"additional axiom at {name}: {key}"
      if ci.getUsedConstantsAsSet.contains `sorryAx then
        throw <| IO.userError s!"admitted declaration at {name}: {key}"
      -- Independent branches sometimes generate the same theorem with
      -- different proof terms. Require the exact interface comparison of
      -- Lean.Replay, and additionally verify every distinct proof term.
      if let some prev := base.find? key <|> fresh[key]? then
        match prev, ci with
        | .thmInfo u, .thmInfo v =>
          unless u.name == v.name && u.type == v.type &&
              u.levelParams == v.levelParams && u.all == v.all do
            throw <| IO.userError s!"different statements share a name at {name}: {key}"
          if u.value == v.value then
            IO.println s!"identical theorem {name} {key}"
            repeated := repeated + 1
          else
            if ci.getUsedConstantsAsSet.contains key then
              throw <| IO.userError s!"recursive duplicate at {name}: {key}"
            let alias := Name.num `_B2CheckedDuplicate count
            if (base.find? alias).isSome || fresh.contains alias then
              throw <| IO.userError s!"duplicate audit name {alias}"
            let extra : TheoremVal := { v with name := alias, all := [alias] }
            fresh := fresh.insert alias (.thmInfo extra)
            IO.println s!"extra proof {name} {key} as {alias}"
            additional := additional + 1
        | _, _ => throw <| IO.userError s!"different declarations share a name at {name}: {key}"
        continue
      if ci.isUnsafe || ci.isPartial then
        IO.println s!"excluded by kernel replay {name} {key}"
        excluded := excluded + 1
      fresh := fresh.insert key ci
  IO.println s!"checking {files.length} modules, {count} entries over {ext.length} imported modules"
  IO.println s!"excluded {excluded} unsafe or partial entries"
  IO.println s!"identical {repeated} copies of equation theorems"
  unless fresh.size + repeated == count do
    throw <| IO.userError "incomplete declaration set"
  let checked ← base.replay fresh
  IO.println s!"verified {additional} extra proofs"
  IO.println s!"replayed {files.length} modules, {count} entries"
  checked.freeRegions
