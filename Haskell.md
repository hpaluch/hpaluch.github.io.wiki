# Haskell Quick Start

How to quickly create and run Hello world in Haskell.

OS: openSUSE LEAP 15.4

Install these packages:
```bash
sudo zypper in cabal-install ghc-compiler
```

Create empty project using:
```bash
mkdir -p ~/projects/haskell/hello-cabal
cd ~/projects/haskell/hello-cabal
cabal init  -n
```
To build and run invoke:
```bash
cabal run
```

# Resources

Very important - understanding IO (Monads) - functions that have side effect:
- https://wiki.haskell.org/Introduction_to_IO
  - above link is critical to understand how to invoke more than one function
    from main (which most programs are supposed to do)



