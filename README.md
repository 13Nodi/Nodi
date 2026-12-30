# Nodi (NODI)

*A river starts with one drop.*

Nodi is an experimental cryptocurrency forked from Litecoin Core v0.21.5.8.

## Specifications

| Item | Value |
|---|---|
| Algorithm | Scrypt (Proof of Work) |
| Block time | 2.5 minutes |
| Block reward | 50 NODI |
| Halving | every 210,000 blocks |
| Max supply | 21,000,000 NODI |
| Port | 9433 |
| Address prefix | nodi1 |

## Build (Ubuntu)

~~~
bash nodi.sh
~~~

The source is downloaded and built in `~/nodi`.

## Run

~~~
mkdir -p ~/.nodi
~/nodi/src/litecoind -datadir=$HOME/.nodi -daemon
~/nodi/src/litecoin-cli -datadir=$HOME/.nodi getblockchaininfo
~~~

## Status

Experimental. There is no public network yet, and NODI has no monetary value.

## License

MIT, same as Litecoin Core.
