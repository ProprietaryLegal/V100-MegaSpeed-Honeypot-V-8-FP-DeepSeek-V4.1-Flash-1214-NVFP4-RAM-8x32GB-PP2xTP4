# V100 Megaspeed Honeypot V-8 FP: DeepSeek V4.1 Flash on eight V100s and memory

![DeepSeek V4.1 Flash on eight V100s and memory, on our own engine: reads a 128K prompt at 8,854 tokens a second, writes code at 360 in one chat and 600 in two, and begins to answer the next turn after 0.41 seconds](docs/img/banner.png)

Built by **Nick Mermiges, Esq.**, founder of [PLI Labs](https://proprietarylegal.ai/labs.html) · [proprietarylegal.ai](https://proprietarylegal.ai)

DeepSeek-V4.1-Flash-1214 on two boards of four used Tesla V100s. **FP is for full precision:** every routed expert stays in DeepSeek's own 4 bits. That is 289 GB, more than eight cards hold, so the computer's memory keeps them all and the cards those that are asked for most. It runs on [our own engine](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-Engine) in Rust and CUDA, with DeepSeek's drafter, tools, and the OpenAI and Anthropic APIs.

<picture>
  <source media="(max-width: 600px)" srcset="docs/img/then-now-narrow.png">
  <img alt="Then and now, DeepSeek V4.1 Flash on the same eight V100s and memory. In its first release, December 30, 2026: reading a 128K prompt 7,464 tokens a second, writing 212 on code and 146 on prose in one chat, the next turn after 1.02 seconds. Now: 8,854, 360, 213 and 0.41 seconds" src="docs/img/then-now.png" width="100%">
</picture>

## Run it

```bash
git clone https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-8-FP-DeepSeek-V4.1-Flash-1214-NVFP4-RAM-8x32GB-PP2xTP4 honeypot-v-8-fp
cd honeypot-v-8-fp
./run.sh 0 1 2 3 4 5 6 7      # as nvidia-smi numbers them, four per NVLink board
```

`run.sh` fetches and builds the engine, downloads DeepSeek's weights (510 GB), checks every file, packs them for the cards and serves on 127.0.0.1:8000.

You need eight V100-SXM2 32 GB on two NVLink boards of four, 501 GB of memory (or 305 GB with the n-gram tables on a drive, which is slower), 1.1 TB of disk, NVIDIA driver 570 to 580, the [CUDA 12.8 toolkit](https://developer.nvidia.com/cuda-12-8-0-download-archive), g++ 13, Rust with `rustup`, and Python 3.9 or later. [Memory, settings and updates](docs/details.md#run-it).

## Speed

| Prompt | Reads | Writes code | Writes prose | First word after |
|---|---:|---:|---:|---:|
| 1K | 2,078 | 360 | 201 | 0.49 s |
| 8K | 5,885 | 360 | 213 | 1.39 s |
| 32K | 8,734 | 350 | 207 | 3.75 s |
| 128K | 8,854 | 327 | 202 | 14.8 s |

Tokens a second, one chat, 185 W a card, January 1, 2027. Two chats of 8K write 600 of code together. [Every figure, and how it was measured](docs/details.md#speed).

<a id="quality"></a>It solves 98.8 % of HumanEval. [What else was tested](docs/details.md#quality).

## Good to know

- Tried from a fresh clone on one machine, with the packs ready. Not tried: the download, any other machine.
- The same question can get other words another time, also at temperature 0. [Why, and how to stop it](docs/details.md#limits).
- A bare "Hi" without a system prompt often gets a broken answer, a fault of the 1214 weights.
- Finished chats stay on the cards only, as long as there is room.

## More

[Details](docs/details.md) · [Changes](CHANGELOG.md) · [Asking it over HTTP](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-Engine/blob/main/docs/http.md)

DeepSeek on other numbers of cards: [V-12](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-12-DeepSeek-V4.1-Flash-1214-NVFP4-12x32GB-PP3xTP4), [V-8](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-8-DeepSeek-V4.1-Flash-1214-EXL3-8x32GB-PP2xTP4) with smaller experts, [V-4](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-4-DeepSeek-V4.1-Flash-1214-NVFP4-RAM-4x32GB-TP4).

Until December 30, 2026 this repository held **Volta Max uPLIft**, our build for DeepSeek's October model, now on [its own branch](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-V-8-FP-DeepSeek-V4.1-Flash-1214-NVFP4-RAM-8x32GB-PP2xTP4/tree/volta-max-uplift-1017).

## Work with PLI Labs

[PLI Labs](https://proprietarylegal.ai/labs.html) is the open research arm of Proprietary Legal Intelligence. PLI builds
AI around an organization's own work product: retrieval over its documents, staged workflows, validation of every output
and attorney review before anything goes out. This stack is how we run that privately, on hardware we own. If you want
private, on-prem LLM serving of your own, from choosing the hardware to the measured stack and the workflows on top, we
consult on exactly that: [proprietarylegal.ai](https://proprietarylegal.ai).

## Credits and licence

[Apache License 2.0](LICENSE). The model is DeepSeek's ([MIT](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214)). Whose work is in the engine: [its credits](https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-Engine#credits). Thanks above all to 1CatAI, the vLLM project, and Dennis Vertzyas's [v100-skinny](https://github.com/dnv2003/v100-skinny).
