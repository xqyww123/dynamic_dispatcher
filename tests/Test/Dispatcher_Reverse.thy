theory Dispatcher_Reverse
  imports Dynamic_Dispatcher_Base.Dispatcher_Provider Dynamic_Dispatcher_Base.Dispatcher_Client
begin

ML \<open>
val _ = \<^assert> (Dispatcher_Client.pair \<^theory> = SOME (42, true));
val _ = \<^assert> (is_none (Dispatcher_Client.pair \<^theory>\<open>Dispatcher_Client\<close>));
val _ = \<^assert> (is_none (Dispatcher_Client.pair \<^theory>\<open>Dispatcher_Provider\<close>));
\<close>

end
