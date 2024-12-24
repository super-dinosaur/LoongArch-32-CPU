onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib inst_test7_opt

do {wave.do}

view wave
view structure
view signals

do {inst_test7.udo}

run -all

quit -force
