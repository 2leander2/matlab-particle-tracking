function call_polint, xa, ya, x
  compile_opt idl2
  polint, xa, ya, x, y, dy
  return, {y:y, dy:dy}
end
