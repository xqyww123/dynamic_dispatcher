theory Dispatcher_Connected
  imports Dispatcher_Client Dispatcher_Provider
begin

ML \<open>
val _ = \<^assert> (Dispatcher_Client.pair \<^theory> = SOME (42, true));
val _ = \<^assert> (is_none (Dispatcher_Client.late \<^theory>));
val get_string = @{dynamic_feature Example.id :: \<open>string -> string\<close>};
val _ = \<^assert> (the (get_string (Context.the_global_context ())) "a" = "a");
\<close>

end
