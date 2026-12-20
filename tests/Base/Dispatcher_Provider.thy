theory Dispatcher_Provider
  imports Pure
begin

ML \<open>
structure Example =
struct
  structure Nested = struct fun id x = x end;
  val pair = (42, true);
end;
val _ = Theory.setup @{provide_feature Example.id = Example.Nested.id};
val _ = Theory.setup @{provide_feature Example.pair};
structure Example = struct val pair = (0, false) end;
\<close>

end
