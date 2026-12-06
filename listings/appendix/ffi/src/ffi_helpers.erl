%% ANCHOR: all
-module(ffi_helpers).
-export([get_env/1, uptime/0, describe/1]).

%% Gleam Strings are UTF-8 binaries; os:getenv wants a charlist.
%% Gleam's Result is {ok, Value} or {error, Reason}, and Nil is the atom nil.
get_env(Name) ->
    case os:getenv(unicode:characters_to_list(Name)) of
        false -> {error, nil};
        Value -> {ok, unicode:characters_to_binary(Value)}
    end.

uptime() ->
    {Milliseconds, _SinceLastCall} = erlang:statistics(wall_clock),
    Milliseconds.

%% A Gleam constructor with fields is a tuple tagged with the constructor's
%% name in snake_case: Celsius(21.5) is {celsius, 21.5}.
describe({celsius, Degrees}) ->
    unicode:characters_to_binary(io_lib:format("~.1f°C", [Degrees]));
describe({fahrenheit, Degrees}) ->
    unicode:characters_to_binary(io_lib:format("~.1f°F", [Degrees])).
%% ANCHOR_END: all
