theory Dispatcher_Client
  imports Pure
begin

ML \<open>
structure Dispatcher_Client =
struct
  val table = @{dynamic_feature Example.id :: \<open>thm Symtab.table -> thm Symtab.table\<close>};
  val pair = @{dynamic_feature Example.pair :: \<open>int * bool\<close>};
  val late = @{dynamic_feature Example.late :: \<open>int -> int\<close>};
end;
val _ = \<^assert> (is_none (Dispatcher_Client.table (Context.the_global_context ())));
\<close>

end
