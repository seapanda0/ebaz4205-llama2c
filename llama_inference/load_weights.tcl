connect
targets -set -filter {name =~ "APU*"}
rst -cores
ps7_init
ps7_post_config
targets -set -filter {name =~ "*MPCore #0"}

# Write model weights
dow -data stories15M_q80.bin 0x08000000
dow -data tokenizer.bin      0x09100000
# Meta sections
mwr 0x09200000 [file size stories15M_q80.bin]
mwr 0x09200004 [file size tokenizer.bin]

# Read first two bytes of the model
mrd 0x08000000 2