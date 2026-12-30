# Changes

## 2026-12-30: engine 4.1.1

With the n-gram tables on a drive, a prompt of some thousand tokens could end the server: a fixed limit of time ran out while the drive still delivered. Now every limit counts from the last row that came. The figures of the page were measured with 4.1. Nothing changed for tables in memory.

## 2026-12-30: V-8 FP

This repository now holds DeepSeek-V4.1-Flash-1214 on eight V100s with every routed expert at DeepSeek's own 4 bits and a part of them in the computer's memory, on our own engine. The build of November for the October model, Volta Max uPLIft, is on the branch `volta-max-uplift-1017` and under the tag `volta-max-uplift-1017-final`.
