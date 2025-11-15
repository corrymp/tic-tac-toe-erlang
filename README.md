# Overview

As addressed in [my prior project](https://github.com/corrymp/hello-erlang), I have found functional programing to be quite interesting, and started learning Erlang to better understand the underlying systems at play and improve my abilities as a developer.

This project is an implementation of ['Meta Tic-Tac-Toe'](https://en.wikipedia.org/wiki/Ultimate_tic-tac-toe), also known as 'Ultimate Tic-Tac-Toe' and 'Super Tic-Tac-Toe', written in Erlang.

The goal in making this was to help me really grasp functional concepts such as statelessness.
This is only the second project I have written in Erlang, but I have very much enjoyed using it and already found myself using some of the underlying concepts in other languages.

You play by moving around the board using the arrow keys, and make a move by pressing `Enter`.
You are able to force a turn by pressing `x` or `o`, and capture a full board space by pressing `x + shift` or `o + shift`.
Once the game is over, press `n` to start a new one, or press `q` at any time to quit the program.

# Development Environment

Made in VSCode using the [erlang extension](https://marketplace.visualstudio.com/items?itemName=pgourlain.erlang) by Pierrick Gourlain.

Written in Erlang: a functional language made in 1986 with fault tolerance, hot-swapping, and concurrency suitable for many use-cases.

# Useful Websites

* [Fireship's video overview of Erlang](https://youtu.be/M7uo5jmFDUw), for getting started
* [The official documentation](https://www.erlang.org/doc/readme.html), particularly the example [normal Tic-Tac-Toe implementation](https://www.erlang.org/doc/apps/stdlib/terminal_interface.html)
* [The Desmos Graphing calculator](https://www.desmos.com/calculator) for figuring out the all math involved

# Future Work

* Move restrictions: if following the rules, the players should only be able to play in specific boards determined by where the prior move was made.
  This has not yet been implemented.

* Preserve markers: currently, the board capture markers are partially overwritten by the selection marker.

* Win detection: doesn't work in every case.
  Needs looked into.
