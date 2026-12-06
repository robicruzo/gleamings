%% Helpers for the Gleamings exercise runner (test/gleamings.gleam).
%%
%% You never need to edit this file. It finds the exercise test modules,
%% runs each test in its own process with a timeout, and turns Gleam's
%% crash reports into data the runner can print nicely.
-module(gleamings_ffi).
-export([test_modules/0, tests_in/1, run_test/2, quiet_logger/0]).

-define(TIMEOUT_MS, 5000).

%% Crashing processes are expected while exercises are unfinished, and the
%% BEAM's logger would print a full crash report for each one. The runner
%% reports failures itself, so the logger is silenced.
quiet_logger() ->
    logger:set_primary_config(level, none),
    nil.

%% Every compiled module named chNN_..._test, sorted by name.
test_modules() ->
    Dir = filename:dirname(code:which(gleamings)),
    Beams = filelib:wildcard("ch*_test.beam", Dir),
    Names = [list_to_binary(filename:basename(B, ".beam")) || B <- Beams],
    lists:sort(Names).

%% Every exported zero-arity function named ex..._test, sorted by name.
tests_in(Module) ->
    Mod = binary_to_atom(Module),
    Exports = Mod:module_info(exports),
    Names = [atom_to_binary(F) || {F, 0} <- Exports, is_exercise(F)],
    lists:sort(Names).

is_exercise(F) ->
    S = atom_to_list(F),
    lists:prefix("ex", S) andalso lists:suffix("_test", S).

run_test(Module, Function) ->
    Mod = binary_to_atom(Module),
    Fun = binary_to_atom(Function),
    Parent = self(),
    Ref = make_ref(),
    {Pid, Mon} = spawn_monitor(fun() ->
        Result =
            try
                Mod:Fun(),
                {ok, nil}
            catch
                error:Reason:Stack -> {error, describe(Reason, Stack)};
                exit:Reason:Stack -> {error, describe(Reason, Stack)};
                throw:Reason:Stack -> {error, describe(Reason, Stack)}
            end,
        Parent ! {Ref, Result}
    end),
    receive
        {Ref, Result} ->
            erlang:demonitor(Mon, [flush]),
            Result;
        {'DOWN', Mon, process, Pid, Reason} ->
            {error, describe(Reason, [])}
    after ?TIMEOUT_MS ->
        erlang:demonitor(Mon, [flush]),
        exit(Pid, kill),
        {error, {failure, <<"timeout">>,
                 <<"The test did not finish within 5 seconds. "
                   "Is something waiting for a message that never arrives?">>,
                 []}}
    end.

%% Gleam panics are maps with a gleam_error key. Everything else is shown
%% using Gleam's own inspect so it looks like Gleam syntax.
describe({#{gleam_error := _} = Map, Stack}, _) when is_list(Stack) ->
    %% A linked process (such as an actor) crashed and took the test with it.
    describe(Map, Stack);
describe(#{gleam_error := Kind} = Map, _Stack) ->
    Message = maps:get(message, Map, <<"">>),
    Line = maps:get(line, Map, 0),
    Details = details(Kind, Map),
    Code = source_snippet(Map),
    {failure, atom_to_binary(Kind), Message,
     [{<<"line">>, integer_to_binary(Line)} | Code] ++ Details};
describe(Reason, Stack) ->
    Where = case Stack of
        [{M, F, A, _} | _] when is_integer(A) ->
            [{<<"in">>, iolist_to_binary(io_lib:format("~s:~s/~p", [M, F, A]))}];
        [{M, F, Args, _} | _] when is_list(Args) ->
            [{<<"in">>, iolist_to_binary(io_lib:format("~s:~s/~p", [M, F, length(Args)]))}];
        _ -> []
    end,
    {failure, <<"crash">>, inspect(Reason), Where}.

details(assert, #{kind := binary_operator, left := L, right := R}) ->
    [{<<"left">>, inspect(maps:get(value, L))},
     {<<"right">>, inspect(maps:get(value, R))}];
details(assert, #{kind := function_call, arguments := Args}) ->
    [{<<"argument">>, inspect(maps:get(value, A))} || A <- Args,
                                                      maps:get(kind, A) =/= literal];
details(let_assert, #{value := V}) ->
    [{<<"value">>, inspect(V)}];
details(_, _) ->
    [].

source_snippet(#{file := File, start := Start, 'end' := End}) ->
    case file:read_file(File) of
        {ok, Bin} when byte_size(Bin) >= End ->
            Snippet = binary:part(Bin, Start, End - Start),
            [{<<"code">>, Snippet}];
        _ -> []
    end;
source_snippet(_) ->
    [].

inspect(Term) ->
    'gleam@string':inspect(Term).
