# HaskellVSS

A CLI tool for splitting a file into multiple secret shares, and reconstructing the file from shares, using Feldman's Verifiable Secret Sharing. 

## Setup 
The program is built using cabal which will also download the `crypto-rng` dependency used for secure random number generation. In the top-level directory of the respository:
```
cabal build
```
Then to run it either run the compiled executable `haskellvss` in (a subdirectory of) `dist-*` folder or:
```
cabal run -- haskellvss <arguments...>
```

## Usage
The CLI assumes that the secret (content of the file to be split) is an integer, of size at most 2046 bits.
The following commands can be passed to the CLI as command-line arguments. The argument placeholders in form of `<argument>` should be replaced with actual argument, without the angled brackets.
```bash
    split <secret_file> <total_shares> <threshold_shares> - Splits the content of the provided file into <total_shares> many shares, out of which <threshold> are needed to reconstruct the secret. The shares will be saved in files named <secret_file>_share_<x> and commitments to <secret_file>_commitments.
    verify <share_file> <commitments_file> - Verifies whether the share at <share_file> is valid according to the commitments at <commitments_file>. This is also performed automatically by the reconstruct command.
    reconstruct <commitments_file> <secret_file_out> <share_file_1> ... <share_file_k> - Processes the shares in <share_file_x>, verifies each one according to the commitments in <commitments_file> and writes the reconstructed secret (if successful) to <secret_file_out>. Otherwise prints an error message to standard output.
    help - Prints these instructions again.
```

## Example
```bash
$ echo 251925172 > secret 

$ cabal run -- haskellvss split secret 5 3
Secret has been split. Writing to files.
[Sucess] Shares written to files.

$ cabal run -- haskellvss verify secret_share_2 secret_commitments      # it is not mandatory to run this step manually, the reconstruct command verifies each share automatically and drops any shares which fail verifiaciton
[Sucess] Share is valid.

$ cabal run -- haskellvss reconstruct secret_commitments secret_reconstructed secret_share_2 secret_share_4 secret_share_3
[Sucess] Secret reconstructed. Writing to file.

$ cat secret_reconstructed
Secret 251925172
```

Extension of example above where `secret_share_2` was tampered with (its `shareValue` was changed):
```bash
...

$ cabal run -- haskellvss verify secret_share_2 secret_commitments      
[Error] Share is invalid.

$ cabal run -- haskellvss reconstruct secret_commitments secret_reconstructed secret_share_2 secret_share_4 secret_share_3

[Error] Not enough valid shares to reconstruct secret!

# however if we pass 4 shares, 3 of which are valid, the threshold is met and the secret is reconstructed even though share_2 is invalid
$ cabal run -- haskellvss reconstruct secret_commitments secret_reconstructed secret_share_2 secret_share_4 secret_share_3 secret_share_5
[Sucess] Secret reconstructed. Writing to file.
```
