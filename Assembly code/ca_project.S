
# Fibonacci program 
# Set switches SW0-SW3 to n (1-15). The LEDs show the first n
# Fibonacci numbers: 0, 1, 1, 2, 3, 5, 8, 13 ... 
# LED15 is on while the sequence is running.
# Memory map:  RAM / stack = 0..511   LEDs = 0x200 (512)   Switches = 0x300 (768)
# New instructions used: lui, blt, slli        Stack: fib saves ra

main:
    addi sp, zero, 508      # sp = top of RAM (stack starts here)
    addi s0, zero, 0x300    # s0 = switch address (768)
    addi s1, zero, 0x200    # s1 = LED address (512)
    addi s2, zero, 1        # s2 = 1
    slli s2, s2, 15         # SLLI: s2 = 1 << 15 = 0x8000 (LED15 = "running" light)

wait:                       # ---------- WAIT: do nothing until switches are set ----------
    sw   zero, 0(s1)        # LEDs = 0 (all off)
    lw   a0, 0(s0)          # a0 = switch value
    andi a0, a0, 15         # keep only bits 0-3 = SW0-SW3 (ignore all other switches)
    addi t0, zero, 1        # t0 = 1
    blt  a0, t0, wait       # BLT: if a0 < 1 (switches = 0) keep waiting
    jal  ra, fib            # call fib(a0); ra = return address
    jal  zero, wait         # fib finished -> wait again

fib:                        # ---------- FIB(a0 = how many numbers to show) ----------
    addi sp, sp, -4         # STACK: make room for one word (sp 508 -> 504)
    sw   ra, 0(sp)          # STACK: save return address (delay call will overwrite ra)
    addi s3, zero, 0        # s3 = current Fibonacci number  (starts at 0)
    addi s4, zero, 1        # s4 = next Fibonacci number     (starts at 1)
floop:
    or   t0, s3, s2         # t0 = current number with LED15 on
    sw   t0, 0(s1)          # show it on the LEDs
    jal  ra, delay          # wait ~1 second (ra is overwritten here)
    addi a0, a0, -1         # one less number left to show
    beq  a0, zero, done     # if none left -> finished
    add  t1, s3, s4         # t1 = current + next
    addi s3, s4, 0          # current = next
    addi s4, t1, 0          # next    = t1
    jal  zero, floop        # show the next number
done:
    lw   ra, 0(sp)          # STACK: restore the original return address
    addi sp, sp, 4          # STACK: free the space (sp 504 -> 508)
    jalr zero, 0(ra)        # return to main (back to wait)

delay:                      # ---------- DELAY: ~1 second at 1 MHz ----------
    lui  t0, 0x80           # LUI: t0 = 0x80 << 12 = 0x80000 = 524288
dloop:
    addi t0, t0, -1         # t0 = t0 - 1
    blt  zero, t0, dloop    # BLT: if 0 < t0 keep looping
    jalr zero, 0(ra)        # return to fib
# 2 instructions x 524288 loops = 1,048,576 clock cycles = ~1.05 s at 1 MHz