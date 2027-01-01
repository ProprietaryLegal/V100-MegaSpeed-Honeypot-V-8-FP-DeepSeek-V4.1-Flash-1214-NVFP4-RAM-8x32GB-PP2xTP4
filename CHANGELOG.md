# Changes

## 2027-01-01: engine 5.1.1, a shorter page

The program is the one of engine 5.1, and so are the figures. The details of the page are in [docs/details.md](docs/details.md). [Release notes](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-Engine/releases/tag/v5.1.1)

## 2027-01-01: engine 5.1

Eight V100s with the experts in the computer's memory: a prompt of 128K tokens is read at 8,854 tokens a second (7,464 before), code is written at 360 after 8K (212), prose at 213 (146), two chats of 8K together write 600 of code, and a next turn begins to answer after 0.41 s (1.02 s). The pack stays as it is. [Release notes](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-Engine/releases/tag/v5.1)

## 2026-12-30: engine 4.1.1

With the n-gram tables on a drive, a prompt of some thousand tokens could end the server: a fixed limit of time ran out while the drive still delivered. Now every limit counts from the last row that came. The figures of the page were measured with 4.1. Nothing changed for tables in memory.

## 2026-12-30: V-8 FP

This repository now holds DeepSeek-V4.1-Flash-1214 on eight V100s with every routed expert at DeepSeek's own 4 bits and a part of them in the computer's memory, on our own engine. The build of November for the October model, Volta Max uPLIft, is on the branch `volta-max-uplift-1017` and under the tag `volta-max-uplift-1017-final`.
