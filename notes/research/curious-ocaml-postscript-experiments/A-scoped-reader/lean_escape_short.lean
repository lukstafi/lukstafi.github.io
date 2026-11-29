-- The escape of lean_escape.lean in its shortest form, as the essay prints it.
def main : IO Unit := do
  let h ← IO.FS.withFile "three.txt" .read (fun h => pure h)
  IO.println (← h.getLine)
