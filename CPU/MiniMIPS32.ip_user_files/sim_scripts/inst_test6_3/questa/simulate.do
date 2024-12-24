onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib inst_test6_opt

do {wave.do}

view wave
view structure
view signals

do {inst_test6.udo}

run -all

quit -force
