-- The Ask example as a reader monad: forgetting to run the handler.
def greeting : ReaderT String IO String := do
  return "Hello, " ++ (← read)

def main : IO Unit := do
  IO.println (← greeting.run "reader")
  IO.println (← greeting)
