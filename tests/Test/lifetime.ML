(*  Title:      Dynamic_Dispatcher_Test/lifetime.ML
    Author:     Dynamic Dispatcher contributors

Check that a live lookup and its stored injector do not retain the
antiquotation's temporary proof context.
*)

structure Dispatcher_Lifetime =
struct

structure Marker = Proof_Data
(
  type T = int Unsynchronized.ref option;
  fun init _ = NONE;
);

val weak = Unsynchronized.ref (NONE: int Unsynchronized.weak_ref option);

fun mark ctxt =
  let
    val r = Unsynchronized.ref 42;
    val _ = weak := SOME (Weak.weak (SOME r));
  in (K ("", "()"), Marker.put (SOME r) ctxt) end;

val _ = Theory.setup
  (ML_Antiquotation.declaration \<^binding>\<open>mark_context\<close> (Scan.succeed ())
    (fn _ => fn () => mark));

fun check live =
  (ML_Heap.full_gc (); ML_Heap.full_gc ();
   \<^assert> (Unsynchronized.weak_active (the (!weak)) = live));

fun test debug =
  let
    val flags: ML_Compiler.flags =
     {environment = ML_Env.Isabelle, redirect = false, verbose = false,
      catch_all = false, debug = SOME debug, writeln = writeln, warning = warning};
    fun eval text = ML_Context.eval_source flags (Input.string text);
    val key =
      if debug then \<^unchecked_name>\<open>Late.debug\<close>
      else \<^unchecked_name>\<open>Late.normal\<close>;
    val _ = eval "val _ = @{mark_context}; val keep_alive = @{context}";
    val _ = check true;
    val _ = eval ("val _ = @{mark_context}; val pending = @{dynamic_feature " ^
      key ^ " :: \"int -> int\"}");
    val _ = check false;
    val _ = eval ("val _ = Theory.setup @{provide_feature " ^ key ^ " = Later.inc}");
    val _ = eval "val _ = @{mark_context}; \
      \val bound = @{dynamic_feature Example.late :: \"int -> int\"}";
    val _ = check false;
    val _ = eval "val _ = List.app (fn lookup => \
      \@{assert} (the (lookup (Context.the_global_context ())) 42 = 43)) [pending, bound]";
  in () end;

(*Do not export the positive control's pinned context.*)
val _ = List.app (fn debug =>
  Context.setmp_generic_context (Context.get_generic_context ()) test debug) [false, true];

end;
