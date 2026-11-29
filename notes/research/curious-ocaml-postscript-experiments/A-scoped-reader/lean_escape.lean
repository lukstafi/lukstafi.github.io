-- A handle escapes from IO.FS.withFile and is read from afterwards.
-- `openFds` asks lsof whether this process still has three.txt open.

def openFds : IO String := do
  let pid ← IO.Process.getPID
  let out ← IO.Process.output { cmd := "lsof", args := #["-p", toString pid] }
  let hits := out.stdout.splitOn "\n" |>.filter (fun l => (l.splitOn "three.txt").length > 1)
  return s!"{hits.length} open descriptor(s) on three.txt"

@[noinline] def readOne (h : IO.FS.Handle) : IO String := h.getLine

def main : IO Unit := do
  IO.FS.writeFile "three.txt" "first\nsecond\nthird\n"
  -- (1) normal use: the handle does not escape.
  let l ← IO.FS.withFile "three.txt" .read (fun h => h.getLine)
  IO.println s!"(1) read {l.trimAsciiEnd}; after withFile: {← openFds}"
  -- (2) the handle escapes as the result.
  let h ← IO.FS.withFile "three.txt" .read (fun h => do
    let l ← h.getLine
    IO.println s!"(2) inside withFile read {l.trimAsciiEnd}"
    pure h)
  IO.println s!"    after withFile returned the handle: {← openFds}"
  let l2 ← readOne h
  IO.println s!"    read through the escaped handle: {l2.trimAsciiEnd}"
  IO.println s!"    after the last use of h: {← openFds}"
  -- (3) the consumer throws inside withFile.
  try
    let () ← IO.FS.withFile "three.txt" .read fun (h : IO.FS.Handle) => do
      let _ ← h.getLine
      throw (IO.userError "consumer gave up")
  catch e => IO.println s!"(3) caught: {e}; after withFile: {← openFds}"
