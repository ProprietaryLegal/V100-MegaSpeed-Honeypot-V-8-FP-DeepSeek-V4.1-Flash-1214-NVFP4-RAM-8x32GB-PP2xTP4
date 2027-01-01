# V-8 FP in detail: DeepSeek V4.1 Flash on eight V100s and memory

[Back to the front page](../README.md) · [Then and now](#then-and-now) · [Run it](#run-it) · [Speed](#speed) · [How it works](#how-it-reads-and-writes-with-a-part-of-the-model-in-ram) · [Quality](#quality) · [Limits](#limits)

The number is the number of cards: [V-4](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-4-DeepSeek-V4.1-Flash-1214-NVFP4-RAM-4x32GB-TP4), [V-8](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-8-DeepSeek-V4.1-Flash-1214-EXL3-8x32GB-PP2xTP4), [V-12](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-12-DeepSeek-V4.1-Flash-1214-NVFP4-12x32GB-PP3xTP4). **FP is for full precision:** all 15,360 routed experts stay as DeepSeek published them, in 4 bits, and none is squeezed further. They take 289 GB and eight cards have 256, so the computer's memory holds them all and the cards keep 12,512 of them: at the start those that public texts ask for most, later more and more those that your own chats use.

It runs on our own engine, the [V100 Megaspeed Honeypot engine](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-Engine): one program in Rust with CUDA kernels for the V100, and no Python while it serves. With DeepSeek's own drafter, tools, reasoning, and the OpenAI and Anthropic APIs. The two boards share the model between them (PP2), and the four cards of a board share each layer (TP4).

## Then and now

Then is the first release of this build, December 30, 2026 (version 4.1 of the engine). Now is version 5.1, January 1, 2027. The same eight cards at 185 W, one chat, temperature 0, thinking off, 1,024 tokens of answer, prompts the server had never seen. Tokens a second, then → now:

| Prompt | Reads | First word after | Writes code | Writes prose |
|---|---:|---:|---:|---:|
| 1K | 735 → 2,078 | 1.39 → 0.49 s | 214 → 360 | 127 → 201 |
| 8K | 3,476 → 5,885 | 2.36 → 1.39 s | 212 → 360 | 146 → 213 |
| 32K | 6,622 → 8,734 | 4.95 → 3.75 s | 199 → 350 | 140 → 207 |
| 64K | 7,246 → 8,929 | 9.05 → 7.34 s | 204 → 354 | 133 → 194 |
| 128K | 7,464 → 8,854 | 17.6 → 14.8 s | 185 → 327 | 135 → 202 |
| 256K | 7,250 → 8,565 | 36.2 → 30.6 s | 182 → 338 | 140 → 196 |

The next turn of a chat of 131,072 tokens began after 1.02 → 0.41 s with 1,024 new tokens, and after 1.52 → 0.84 s with 4,096. Beside a writing chat another's prompt of 131,072 tokens was read in 26.7 → 22.5 s.

## Run it

`run.sh` fetches the engine in the version that the file [ENGINE](../ENGINE) names and starts its [`scripts/deepseek.sh`](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-Engine/blob/main/scripts/deepseek.sh). That script builds the engine, downloads DeepSeek's own weights (510 GB), checks every file, packs them for the cards and starts the server on 127.0.0.1:8000. At the first start it asks where the n-gram tables shall lie. To update: stop the server, `git pull`, and the same line again.

| You need | |
|---|---|
| Cards | eight V100-SXM2 32 GB on two NVLink boards of four |
| Memory | 501 GB, and leave to lock it (`ulimit -l unlimited`). With less, down to 305 GB, the script reads the n-gram tables from the drive (`ENGRAM=drive`), which is slower: see below |
| Drive | 1.1 TB for the download and the packs, best an NVMe |
| Software | Linux on x86-64, NVIDIA driver 570 to 580, the [CUDA 12.8 toolkit](https://developer.nvidia.com/cuda-12-8-0-download-archive), g++ 13, Rust with `rustup`, Python 3.9 or later for packing |

Settings go in front of the line: `ENGRAM=memory` or `drive`, `CHATS` (3), `LONGEST` (524,288 tokens a chat), `PORT`, `HONEYPOT_HOME` for the weights and packs, `CUDA` for the toolkit, `OPTIONS` for anything else the server takes.

**What was tried.** The start from a fresh clone with the packs ready, on one machine: two boards of four V100-SXM2-32GB and a processor with twelve cores (AVX2). Not tried: the download, the cut for eight cards from the pack made anew, any other machine.

**The n-gram tables on a drive.** The answers stay the same and come more slowly. Tried on 30 December 2026 with one NVMe, while another program was compiling on the machine, `--processor off`: 20 of 20 answers were word for word those from memory. It read a prompt of 6,695 tokens at 633 tokens a second, one of 54K at 752 and one of 128K at 1,214, and wrote code at 134 and prose at 66. With the drive slowed to 20 MB/s the prompt of 54K took 254 seconds, and the answer was still the same.

## Speed

It reads a new prompt of 128K tokens at **8,854 tokens a second** and writes code at **360** after a prompt of 8K, one chat, temperature 0.

Conditions: eight Tesla V100-SXM2-32GB at 185 W, their memory at 1,053 MHz on four and at the stock 877 MHz on four ([how](https://github.com/ProprietaryLegal/v100-memory-clock)), PCIe 3.0 x8 a card, the n-gram tables in memory. Measured 1 January 2027 over HTTP: temperature 0, thinking off, 1,024 tokens of answer, prompts the server had never seen, 1K is 1,024 tokens, medians of two laps.

| Prompt | Reads, tokens/s | First word after | Writes code, tokens/s | Writes prose, tokens/s |
|---|---:|---:|---:|---:|
| 1K | 2,078 | 0.49 s | 360 | 201 |
| 8K | 5,885 | 1.39 s | 360 | 213 |
| 32K | 8,734 | 3.75 s | 350 | 207 |
| 64K | 8,929 | 7.34 s | 354 | 194 |
| 128K | 8,854 | 14.8 s | 327 | 202 |
| 256K | 8,565 | 30.6 s | 338 | 196 |

| Chats at once | Read, tokens/s | Last first word | Write code together | Write prose together |
|---|---:|---:|---:|---:|
| 2 of 1K | 1,926 | 1.06 s | 653 | 353 |
| 3 of 1K | 1,525 | 2.01 s | 713 | 387 |
| 2 of 8K | 4,973 | 3.30 s | 600 | 325 |
| 3 of 8K | 4,442 | 5.53 s | 717 | 362 |
| 2 of 32K | 7,056 | 9.29 s | – | 318 |
| 3 of 32K | 6,599 | 14.9 s | – | 349 |

–: the chats wrote together for less than a second or not at all, too short to measure.

In a chat of 131,072 tokens the next question gets its first word after 0.41 s with 1,024 new tokens and after 0.84 s with 4,096 new tokens. While one chat writes, another's prompt of 131,072 tokens is read in 22.5 s; the writer goes on at 76 tokens a second, with pauses of at most 116 ms. The two laps of a writing figure lay up to 11 % apart.

## How it reads and writes with a part of the model in RAM

- **A long prompt goes through the model a layer at a time**, up to 32,736 tokens together. A missing expert so crosses the bus once for all of them, and it travels while the cards work on the attention.
- **The last twenty layers read only the end of a prompt,** 512 to 515 tokens. DeepSeek serves the model that way itself, with 128, and trained it for that ([technical report](https://arxiv.org/abs/2609.19969), section 3.2.2).
- **An expert that only a few tokens ask for is not fetched.** The processor computes it where it lies, as long as that is faster by what both measured at the start.
- **Four cards share each expert.** Each holds a quarter, and one kernel multiplies and sends the result to its neighbours over NVLink.

## Quality

The experts are DeepSeek's own, unchanged. What can differ is how sums are rounded, so that is what was tested, on 30 December 2026 with version 4.1. Since version 5.1 the processor also computes experts while the model writes, so on 1 January 2027 HumanEval was asked again, and the smoke test and six hidden lines were repeated, all right. The first two checks were not repeated.

- **With every expert computed on the cards** (`--processor off`), 24 of 24 prompts of up to 768 tokens got the same answers, word for word, as from the same model without any offload. Twenty questions asked twice got the same words twice.
- **With the processor's help, as it starts by itself,** the first choice stayed the same at 440 of 450 places in public texts of 64 to 32,768 tokens (97.8 %), and the mean distance of the probabilities was 0.0066 (KL, in nats). In nine of the ten others the two best words were nearly level before.
- **Hidden lines:** 18 of 18 found in prompts of 807 to 61,788 tokens, and one in 97,864 tokens.
- **HumanEval** with thinking on, one try at each of the 164 problems: 98.8 % solved, 93.3 % with EvalPlus's harder tests (version 5.1; with version 4.1 it was 98.2 % and 93.3 %).

## Limits

- Three chats of up to 524,288 tokens at once, as the script starts it. `CHATS` and `LONGEST` change that; more room for chats leaves less for experts.
- The same question can get other words another time, also at temperature 0: which experts the processor computes depends on what lies on the cards, and its sums differ from a card's in the last digits. With `OPTIONS="--processor off" ./run.sh ...` the cards compute them all and the words stay the same; short prompts then take longer to read.
- It wants two boards with NVLink; the boards talk over PCIe.
- Finished chats stay on the cards as long as there is room. There is no store for them in memory or on disk yet.
- Expect broken answers to a bare "Hi" without a system prompt. That is a fault of the 1214 weights.

## What was here before

Until December 30, 2026 this repository held **Volta Max uPLIft**, our build of November for DeepSeek-V4.1-Flash-1017. It is kept as a record on the branch [volta-max-uplift-1017](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-8-FP-DeepSeek-V4.1-Flash-1214-NVFP4-RAM-8x32GB-PP2xTP4/tree/volta-max-uplift-1017) and under the tag `volta-max-uplift-1017-final`. Old links lead here.
