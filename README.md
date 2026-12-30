# Volta Max uPLIft: DeepSeek-V4.1-Flash-1017 on eight V100-SXM2 32 GB cards, as much of the routed work at NVIDIA's NVFP4 precision as fits, every routed expert on the cards (PP2 x TP4)

![Volta Max uPLIft, a build for an October model, superseded by V-8](docs/img/banner.png)

> **Superseded.** This build of November 2026 is kept as a record and cannot be run from this repository alone; for eight V100 cards use its replacement, [V100 Megaspeed Honeypot V-8](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-8-DeepSeek-V4.1-Flash-1214-EXL3-8x32GB-PP2xTP4).

Built by **Nick Mermiges, Esq.**, founder of [PLI Labs](https://proprietarylegal.ai/labs.html) · [proprietarylegal.ai](https://proprietarylegal.ai)

Weights: the experts served at NVFP4 precision are [nvidia/DeepSeek-V4.1-Flash-1017-NVFP4](https://huggingface.co/nvidia/DeepSeek-V4.1-Flash-1017-NVFP4)
(MIT, revision `480550d3`), NVIDIA's NVFP4 pack of [deepseek-ai/DeepSeek-V4.1-Flash-1017](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1017)
(MIT), folded back to MXFP4 bit for bit. The other routed experts, the non-expert tensors and the Engram tables are the
[ISTA-DASLab GSQ-RCO GGUF](https://huggingface.co/ISTA-DASLab/DeepSeek-V4.1-Flash-1017-GSQ-RCO-GGUF) (MIT); the config,
the tokenizer and the DSpark drafter are DeepSeek's. Every file the build serves, the tier maps that say which experts
run at NVFP4 and the serving templates are one download, the
[hot_iq package on Hugging Face](https://huggingface.co/ProprietaryLegal/Volta-Max-uPLIft-FP4-DeepSeek-V4.1-Flash-1017-hot_iq-8xV100-SXM2-PP2xTP4)
(556 GB). This repository holds no weights, no packs and no compiled libraries, and it downloads nothing.

The public Volta sPLIt branch serves one slot. The two-slot default used later engine work outside that branch. See [the installation limits](RUNNING.md#1-the-engine) before downloading.

This repository is the build's record as of its fourth release (2026-11-13): the engine changes as nine new files and
five patches in [engine/](engine/), the launcher and serving templates in [engine/configs/](engine/configs/), the
source of the prompt-reading kernel library in [engine/kernels/prefill-rb4/](engine/kernels/prefill-rb4/README.md),
the pack builder with its checks and tests in [harness/benchmarks/nvfp4_8r/](harness/benchmarks/nvfp4_8r/), the
measurement scripts in [harness/run/](harness/run/), the closeness test with its receipts in
[quality/closeness-test/](quality/closeness-test/), every measurement in [docs/measurements.md](docs/measurements.md),
the rules fixed before each window in [docs/acceptance/](docs/acceptance/), the plans, the research and the history of
the steps before this build. The routing tally the tiers were planned from is private and not published; the package's
tier maps carry its result, which experts are hot, and nothing else.

The engine is PLI Labs' [Volta sPLIt engine](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-8-DeepSeek-V4.1-Flash-1214-EXL3-8x32GB-PP2xTP4/tree/volta-split-1017): [1CatAI/1Cat-vLLM](https://github.com/1CatAI/1CatRT), the SM70 fork of
vLLM, with the DeepSeek-V4.1-Flash package of [#1277](https://github.com/1CatAI/1CatRT/pull/1277) and Volta sPLIt's
patch series and production patches through 0059. This build adds the routed-expert path only. Its NVFP4 experts run on
the `sm70_skinny` QPN backend of [#742](https://github.com/1CatAI/1CatRT/pull/742) with Dennis Vertzyas'
[v100-skinny](https://github.com/dnv2003/v100-skinny) kernels; its compressed experts run on the engine's IQ expert op.
Attention, the dense layers, the shared expert, the Engram tables, the drafter and the two-stage split are served as the
engine serves them, from the same GGUF.

## Results

The [release record through November 13, 2026](https://github.com/ProprietaryLegal/Volta-Max-uPLIft-FP4-DeepSeek-V4.1-Flash-1017-NVFP4-8xV100-SXM2-PP2xTP4/blob/7ccbffd782da9239582e56ce165b01593d6fe71e/README.md#results) gives the tables, power settings and limits of each test.
See [the measurement notes](docs/measurements.md) for the individual runs.

## The served settings

The default is the package's two-slot template, started by [engine/configs/serve_hot_iq.sh](engine/configs/serve_hot_iq.sh)
with `NVFP4_OPTION=slots2`. vLLM's API server runs with pipeline parallel size 2 and tensor parallel size 4 over the
eight cards, `max-model-len 524288`, `max-num-seqs 2`, `max-num-batched-tokens 8192`, `kv-cache-memory-bytes 268435456`,
`gpu-memory-utilization 0.96`, prefix caching and chunked prefill on, CUDA graphs for 1 to 6 rows in full mode, the
GGUF loader for the non-expert tensors, the IQ4_NL Engram table, DSpark speculative decoding with the FP8 drafter and
five draft tokens, the `deepseek_v41` tool-call parser and the `deepseek_v4` reasoning parser. The routed experts come
from the loader keys:

```yaml
nvfp4_8r_packs: ${PKG}/experts-mxfp4
nvfp4_8r_tier_map: ${PKG}/tier_maps/slots2.json
nvfp4_8r_reserve_bytes: {'0': 4643356672, '20': 7550795776}
nvfp4_8r_residency: hot_iq
nvfp4_8r_prefill_warm: iq          # fast prompt reading; native_staged reads every expert at NVFP4
nvfp4_8r_group_plan: kernel
nvfp4_8r_swiglu: kernel
nvfp4_8r_prefill_swiglu: kernel
nvfp4_8r_prefill_rb: rb4
nvfp4_8r_iq_tail: fused
```

Every one of these keys is required, with no default: a profile without one is refused at boot. The launcher
[run_serve.sh](engine/configs/run_serve.sh) sets the engine's production switch set (listed in the script), the two
request-path switches `VLLM_V41_SYSTEM_IN_PLACE=1` and `VLLM_V41_TOPK_SEG=1024`, the cache log line
`VLLM_V41_PREFIX_LOG=1`, the snapshot hit `VLLM_V41_SNAPSHOT_HIT=1` and the load-time allocator setting
`VLLM_WEIGHT_LOAD_MAX_SPLIT_SCOPE=0`. On two to four slots it sets the engine's multi-slot mode
(`VLLM_V41_MULTI_SEQ=1` with its prompt budget, 16 decode turns and a prompt burst of 2); on one slot it unsets the
cache log line and the snapshot hit, which the engine accepts only in the multi-slot mode. The engine prints "Unknown
vLLM environment variable detected: VLLM_V41_SNAPSHOT_HIT" once per boot, which is expected.

The options: `slots1` and `slots3` (fast reading, one or three slots); `native-slots1` (one slot, native reading, R1's
tiers, `chain` and `rb2` for prompt reading: the reading of the closeness figures).

## Requirements

- Eight Tesla V100-SXM2 32 GB cards (32,510 MiB each) on two NVLink boards of four. Tensor parallelism stays inside a
  board; the pipeline hand-off between boards goes over PCIe. On our host four PLX switches each sit on their own x16
  Gen3 root port with two cards at Gen3 x8 (MEASURED from sysfs).
- Host memory for the package and the native records: the compressed experts' NVFP4 records take 180.8 GB of pinned host
  RAM for native prompt reading. With the expert files in RAM, the two stages loaded in 127 and 156 s.
- Volta has FP16 `mma.sync.m8n8k4` only: no FP4 or FP8 tensor cores, no `cp.async`, no `ldmatrix`. Every 4-bit format
  is decoded in software into FP16 operands, so low-bit experts pay by reading fewer bytes, not by faster math.
  v100-skinny measured a read ceiling of about 879 GB/s on a V100-SXM2 and its QPN kernel at 77 % of it at one row
  (UPSTREAM).
- The Volta sPLIt engine (1Cat-vLLM #1277 with Volta sPLIt's patch series and production patches through 0059) in its own
  source tree and venv (Python 3.12), with this repository's new files and patches applied, and its compiled libraries
  (`v41k.so`, `v41idx.so`, `v41pidx.so`, the sparse prefill library) built from that engine's source; the RB 4 library
  built from [engine/kernels/prefill-rb4/](engine/kernels/prefill-rb4/README.md), or `rb2` in the profile.
- The [hot_iq package](https://huggingface.co/ProprietaryLegal/Volta-Max-uPLIft-FP4-DeepSeek-V4.1-Flash-1017-hot_iq-8xV100-SXM2-PP2xTP4)
  (556 GB), with its `serve/` and `tier_maps/` folders as updated on 2026-11-13.
- For the measurement scripts, a checkout of the Volta sPLIt repository: they call its bench harness read-only.

## Running it

ISTA-DASLab removed revision `ad1e8991` on December 27, 2026. Its replacement uses a different shard layout. The original four IQ2_XXS files and the IQ4_NL Engram file are still in `gguf/` and `engram/` of the [Volta Max uPLIft package](https://huggingface.co/ProprietaryLegal/Volta-Max-uPLIft-FP4-DeepSeek-V4.1-Flash-1017-hot_iq-8xV100-SXM2-PP2xTP4). Use those files for this recipe. The [V-8 template](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-8-DeepSeek-V4.1-Flash-1214-EXL3-8x32GB-PP2xTP4/blob/main/config/template.gguf.xz) contains tensor information and four integer tables. It carries no model weights.

[RUNNING.md](RUNNING.md) gives the steps: the engine, the package and its check, the run directory, the start with
an option and the checks of the boot log, the stop, building from source with your own tally, and the measurement
scripts. [engine/README.md](engine/README.md) describes every engine file, patch and template the steps use.

## What did not work or is not yet good

- **The 216K tool loop's final request runs to the 32,000-token limit inside thinking.** On the close-out boot it gave
  no final answer (stop reason `max_tokens`). Counting it, that request has run to the limit in 3 of 4 runs with the
  group-plan kernel and 5 of 8 on every build of this repository so far. Separate long thinking chats ended normally (0
  of 3 at the limit on the first release's build, 9 of 9 with fast reading). The cause is not established; the test
  keeps no output text.
- **Fast prompt reading's quality is not established.** It changes the output from the first token, and every closeness
  figure was measured with native reading. Its earlier form faulted: the first read of one long chat stopped the host or
  a card three times out of three, until a change to the host's power delivery. Its first long-chat window failed its
  memory check by 64 MiB on the second stage, and the maintainer made it the default over the window's decision line.
- **The slot profiles' quality is not established.** They hold fewer NVFP4 experts than any configuration with a
  closeness or long-chat test, none of those tests ran on them, and no route counter measured their shares.
- **The third release's bench boot crossed the memory line**: 32,000 MiB on the second stage's cards in 38 of 359
  samples, all while prompts of 8K to 256K were served, 2 MiB over the line and 510 MiB below the card's capacity, with
  no out-of-memory line. The fourth release's +32 MiB answers it (31,956 MiB).
- **Host tiers were slow.** Reading experts from host RAM in decode cost 58.0 to 59.4 ms a round against 33.4 without a
  host tier on general text; copy-engine DMA, GPU gather and AVX2 host compute for host-RAM experts were measured and
  none came within about 10 ms a round of all experts on the cards (ESTIMATE from single-card measurements).
- **Compressed records are not official precision.** On synthetic inputs an expert's IQ2-class record is far from its
  official record (relative L2 0.60 to 0.69 in layers 5, 12 and 27, MEASURED 2026-11-09). The hot set is chosen once;
  text unlike the tally's four kinds may route more often to compressed records.
- **Rules that could not resolve small gains.** First runs of a boot carry 2 to 3 ms a round of noise, which hid the
  1.3 ms gains of the SwiGLU kernel and the fused tail from the first-run rule (installed on the second-run reading), and
  first reads in window 17 varied by up to 11.640 s on one build.
- **Three slots on the first accepted tiers** gave INCONCLUSIVE closeness by their rule and were not accepted.
- **The package as first uploaded does not boot on this engine**: it lacks the required kernel keys. Its `serve/` and
  `tier_maps/` folders must be downloaded again (small files).
- **Not established**: answer quality in use; decode on the close-out build at 175 W per card and 1,522 MHz on the bench's sets; the
  speed of two requests together with the window-16 switches on, outside window 18's three prompts; 650K context.

## Open questions at the November 13 close-out

Open since the close-out of 2026-11-13, each to be built and measured alone under a rule written before its data:

- 650K context: about 260 MiB more per card on the first stage and 180 MiB on the second (ESTIMATE), not built.
- A smaller draft model: the experts the drafter leaves unused would free 1.2 to 1.3 GB per card at 99 % of its routes
  (ESTIMATE, on a sample that needs to be larger before a build).
- A fused draft-step kernel, and one launch for the group plan, SwiGLU and tail (ESTIMATE 0.15 to 0.2 ms a round).
- The tool-call parser's trailing line feeds: fixing the round trip at the parser would make the reply come back token
  for token, so the ordinary cache would hit without the snapshot.
- A closeness test with fast reading and on the slot profiles' tiers, the open question of the third release.

The plans are in [docs/plans/](docs/plans/), the measured research on where the time goes in
[docs/research/LANE-RESEARCH.md](docs/research/LANE-RESEARCH.md).

## Related builds

Other PLI Labs builds of DeepSeek-V4.1-Flash-1017 on V100 cards: [Volta 12X AmPLIfy (1017 archive)](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-12-DeepSeek-V4.1-Flash-1214-NVFP4-12x32GB-PP3xTP4/blob/main/docs/legacy-1017.md) ·
[Volta Full NVFP4](https://github.com/ProprietaryLegal/Volta-Full-NVFP4-DeepSeek-V4.1-Flash-8xV100) ·
[Volta sPLIt](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-8-DeepSeek-V4.1-Flash-1214-EXL3-8x32GB-PP2xTP4/tree/volta-split-1017). The Volta
architecture and kernel research they stand on: [volta-v100-research](https://github.com/ProprietaryLegal/volta-v100-research).

## Work with PLI Labs

[PLI Labs](https://proprietarylegal.ai/labs.html) is the open research arm of Proprietary Legal Intelligence. PLI builds
AI around an organization's own work product: retrieval over its documents, staged workflows, validation of every output
and attorney review before anything goes out. This stack is how we run that privately, on hardware we own. If you want
private, on-prem LLM serving of your own, from choosing the hardware to the measured stack and the workflows on top, we
consult on exactly that: [proprietarylegal.ai](https://proprietarylegal.ai).

## Licence

Original documentation and code are Apache-2.0 ([LICENSE](LICENSE)); see [NOTICE](NOTICE). Patches against third-party
code keep that code's licence. No model weights, packs, wheels, compiled libraries, routing tallies or prompt corpora are
distributed here.

## Credits

This build stands on other people's work: DeepSeek (the model, its official MXFP4 experts, the DSpark drafter and the
Engram design), NVIDIA (the NVFP4 pack and its accuracy table), 1CatAI and the authors of 1Cat-vLLM's SM70 work
(yangzhuxinyzx's [#1277](https://github.com/1CatAI/1CatRT/pull/1277), Peuqui's
[#742](https://github.com/1CatAI/1CatRT/pull/742) backend and [#1282](https://github.com/1CatAI/1CatRT/pull/1282),
a candidate in our campaign; [#1387](https://github.com/1CatAI/1CatRT/pull/1387) is ours), Dennis Vertzyas
([v100-skinny](https://github.com/dnv2003/v100-skinny), the QPN kernels and the Volta bandwidth findings), ISTA-DASLab
(the GSQ-RCO GGUF), ggml (the GGUF and IQ formats), the vLLM project, and PLI Labs' Volta sPLIt build with every project
it credits. Every source, with what we took from it, is in [CREDITS.md](CREDITS.md). If you build on this repository,
please credit them as well.
