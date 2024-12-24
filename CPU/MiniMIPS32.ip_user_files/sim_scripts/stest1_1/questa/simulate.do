onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib stest1_opt

do {wave.do}

view wave
view structure
view signals

do {stest1.udo}

run -all

quit -force
