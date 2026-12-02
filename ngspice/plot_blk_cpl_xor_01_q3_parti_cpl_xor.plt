set encoding utf8
set termoption noenhanced
set title "shanmukh-2025112013-q3-parti-cpl-xor"
set xlabel "s"
set grid
unset logscale x 
set xrange [0.000000e+00:1.200000e-08]
unset logscale y 
set yrange [-3.915163e-01:8.221843e+00]
#set xtics 1
#set x2tics 1
#set ytics 1
#set y2tics 1
set format y "%g"
set format x "%g"
set terminal png noenhanced
set out 'plot_blk_cpl_xor_01_q3_parti_cpl_xor.png'
plot 'plot_blk_cpl_xor_01_q3_parti_cpl_xor.data' using 1:2 with lines lw 1 title "v(a)",\
'plot_blk_cpl_xor_01_q3_parti_cpl_xor.data' using 3:4 with lines lw 1 title "v(b)+2",\
'plot_blk_cpl_xor_01_q3_parti_cpl_xor.data' using 5:6 with lines lw 1 title "v(p)+4",\
'plot_blk_cpl_xor_01_q3_parti_cpl_xor.data' using 7:8 with lines lw 1 title "v(pb)+6"
exit
