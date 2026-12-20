theory Dispatcher_Test
  imports Dynamic_Dispatcher_Base.Dispatcher_Connected Dispatcher_Reverse
begin

ML \<open>
val bridge_inject = 11;
val bridge_value = 12;
infix bridge_inject bridge_value;
structure Later = struct fun inc (n: int) = n + 1 end;
val _ = Theory.setup @{provide_feature Example.late = Later.inc};
val get_int = @{dynamic_feature Example.id :: \<open>int -> int\<close>};
val _ = \<^assert> (is_none (Dispatcher_Client.late \<^theory>));
\<close>

ML \<open>
val _ =
  let
    val thy = \<^theory>;
    val tab = Symtab.make [("reflexive", Thm.reflexive \<^cterm>\<open>PROP P\<close>)];
    val _ = \<^assert> (pointer_eq (the (Dispatcher_Client.table thy) tab, tab));
    val _ = \<^assert> (Dispatcher_Client.pair thy = SOME (42, true));
    val _ = \<^assert> (Example.pair = (0, false));
    val _ = \<^assert> (the (Dispatcher_Client.late thy) 41 = 42);
    val _ = \<^assert> (the (get_string thy) "abc" = "abc");
    val _ = \<^assert> (the (get_int thy) 17 = 17);
    val _ = \<^assert> ((op bridge_inject, op bridge_value) = (11, 12));
    fun branch name line =
      Theory.begin_theory (name, Position.none) [\<^theory>\<open>Dispatcher_Client\<close>]
      |> Dynamic_Dispatcher.provide (\<^unchecked_name>\<open>Example.late\<close>, Position.line line)
          \<^unchecked_name>\<open>Integer.square\<close>
      |> Theory.end_theory;
    val left = branch "First" 11;
    val right = branch "Second" 22;
    val msg =
      (Theory.begin_theory ("Duplicate", Position.none) [left, right]; "")
      handle ERROR message => message;
    val _ = \<^assert> (forall (fn s => String.isSubstring s msg)
      ["Duplicate provider", "line 11", "line 22"]);
  in () end;
nonfix bridge_inject bridge_value;
\<close>

ML \<open>
val _ =
  let
    val thy = \<^theory>;
    fun reject expected text =
      let
        val msg =
          (Context.setmp_generic_context (SOME (Context.Theory thy))
            (ML_Context.eval_source ML_Compiler.flags) (Input.string text); "")
          handle ERROR message => message;
      in \<^assert> (String.isSubstring expected msg) end;
  in
    reject "Cannot connect dynamic feature"
      "val _ = @{dynamic_feature Example.pair :: \"int * int\"}";
    reject "Duplicate provider"
      "val _ = Theory.setup @{provide_feature Example.pair}";
    reject "Expected closed ML type"
      "val _ = @{dynamic_feature Example.id :: \"'a -> 'a\"}"
  end;
\<close>

ML \<open>
structure feature_request = struct type t = int end;
datatype collision = inject of int;
infix tag;
fun a tag b = a + b;
type ** = int;
val _ = Theory.setup @{provide_feature Example.add = "Int.+"};
\<close>

ML \<open>
val symbolic = @{dynamic_feature Example.id :: \<open>** -> **\<close>};
val add = @{dynamic_feature Example.add :: \<open>feature_request.t * int -> int\<close>};
val _ = \<^assert> (the (symbolic (Context.the_global_context ())) 42 = 42);
val _ = \<^assert> (the (add (Context.the_global_context ())) (20, 22) = 42);
nonfix tag;
\<close>

ML_file \<open>lifetime.ML\<close>

end
