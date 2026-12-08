# EBAZ4205 (Zynq-7010): bare-metal llama2.c

A Vivado + Vitis Unified (2026.1) project for the EBAZ4205 board
(XC7Z010-CLG400). It runs a tiny Llama 2 language model fully bare-metal on
the Cortex-A9, using int8-quantised inference adapted from
[Andrej Karpathy's llama2.c](https://github.com/karpathy/llama2.c) (`runq.c`).

## Scope: software only, no PL acceleration

This repository is a **pure software** port. All of the inference runs on the
ARM Cortex-A9 (PS), on a single core, in plain C. The model is loaded, run and
sampled entirely by the CPU.

The FPGA fabric (PL) plays **no part in running the model**. The PL design is
a PS7 block design with two AXI GPIOs and a custom AXI4-Lite test IP, left over
from earlier bring-up experiments. The inference code never uses them. They are
kept only because the Vitis platform is built from this hardware export.

Expect about 9 tokens per second on stories15M.

FPGA (PL) acceleration of the model is a separate project in a separate
repository, `ebaz4205-transformer-accel`, which is built on top of this port.
Nothing in this repository depends on it.

## Repository layout

| Path | What it is |
| --- | --- |
| `test_ebaz.xpr` | Vivado project |
| `test_ebaz.srcs/` | Block design (`design_1.bd`) and IP configs (`.xci`) |
| `test_ebaz.gen/.../design_1_wrapper.v` | BD HDL wrapper (the only generated file kept, since the `.xpr` references it) |
| `src/`, `constr/` | Top-level HDL and constraints (`test.xdc`) |
| `ip_repo/axi4_lite_test_1_0/` | Custom AXI4-Lite test IP (HDL, driver, packaging); a bring-up experiment, not used for inference |
| `test_ebaz.xsa` | Hardware export used by the Vitis platform |
| `test_ebaz/` | Vitis platform component (only `vitis-comp.json` and `resources/` are tracked) |
| `llama_inference/` | Vitis application: llama2.c inference (`src/main.c`) |
| `llama_inference/load_weights.tcl` | XSDB script that loads the model and tokenizer into DDR |
| `c_code_backup/hello_world.c` | Earlier AXI GPIO adder test program |
| `xc7z010clg400_pins.csv` | Package pinout reference |

## Getting the model and tokenizer

Neither binary is committed (see `.gitignore`). Both come from
[karpathy/llama2.c](https://github.com/karpathy/llama2.c). The model is the
**stories15M** checkpoint from
[karpathy/tinyllamas](https://huggingface.co/karpathy/tinyllamas), exported in
llama2.c's **version 2 (Q8_0 int8)** format, which is the only format
`main.c` accepts.

```bash
git clone https://github.com/karpathy/llama2.c.git
cd llama2.c

# export.py needs torch and numpy (requirements.txt pins old versions;
# installing these two is usually enough)
pip install torch numpy

# 1. Download the float checkpoint
wget https://huggingface.co/karpathy/tinyllamas/resolve/main/stories15M.pt

# 2. Export as int8-quantised (Q8_0) model, version 2
python export.py stories15M_q80.bin --version 2 --checkpoint stories15M.pt

# 3. The tokenizer: tokenizer.bin is already in the llama2.c repo root
#    (the default Llama 2 tokenizer, 32000 tokens), so just copy it
cp stories15M_q80.bin tokenizer.bin /path/to/test_ebaz/llama_inference/
```

If you only need the tokenizer, download it directly:

```bash
wget https://github.com/karpathy/llama2.c/raw/master/tokenizer.bin
```

### Checking the export

The board prints the model header at startup. A correct export gives:

- magic `0x616b3432` ("ak42"), version `2`
- `dim 288, hidden 768, layers 6, heads 6, kv_heads 6, vocab 32000, seq_len 256, GS 32`
  (export.py picks group size 32 because 288 is not divisible by 64)

The files used here are 17,101,696 bytes (`stories15M_q80.bin`) and 433,869
bytes (`tokenizer.bin`).

### DDR memory map

| Region | Address | Size |
| --- | --- | --- |
| Program (ELF) | `0x0010_0000` | up to `0x0800_0000` |
| Model | `0x0800_0000` | 17 MiB slot |
| Tokenizer | `0x0910_0000` | 1 MiB slot |
| Meta (file sizes) | `0x0920_0000` | 2 words |

A larger model (such as stories42M or stories110M) won't fit in the 17 MiB
model slot. To use one, move `__tok_start` and `__meta_start` in
`llama_inference/src/lscript.ld`, then change the matching `dow`/`mwr`
addresses in `load_weights.tcl`.

## Building from a fresh clone

1. **Vivado:** open `test_ebaz.xpr`, regenerate the block design's output
   products, then run synthesis, implementation and bitstream generation.
   Re-export the hardware with the bitstream to `test_ebaz.xsa`. You can skip
   this step if the committed `.xsa` is current.
2. **Vitis:** open this folder as the workspace. The platform component
   `test_ebaz` keeps only its recipe, so update or recreate it from
   `test_ebaz.xsa` and build it. This regenerates the FSBL, BSP and
   `export/`. Then build `llama_inference`.

## Running on the board

1. Connect JTAG and a USB-UART to **PS UART1 (MIO 24/25), 115200 8N1**.
2. Load the weights into DDR. Run this from `llama_inference/` because the
   script uses relative paths:
   ```bash
   cd llama_inference
   xsdb load_weights.tcl
   ```
   The script resets the cores, runs `ps7_init`, writes both files and their
   sizes, then reads back the first word of the model.
3. Launch the `llama_inference_app_hw_1` debug configuration from Vitis. It
   programs the bitstream, initialises the PS and downloads the ELF.
4. The app starts in chat mode. Type a prompt in the serial terminal. Each
   reply ends with a tokens-per-second report.

If the banner shows `Bad magic number ... (weights not loaded?)`, DDR holds no
model: repeat step 2. DDR is cleared on every power cycle.

## Credits

- [llama2.c](https://github.com/karpathy/llama2.c) by Andrej Karpathy (MIT
  License). `llama_inference/src/main.c` is adapted from its `runq.c`.
- [tinyllamas](https://huggingface.co/karpathy/tinyllamas) stories15M
  checkpoint, trained on TinyStories.
