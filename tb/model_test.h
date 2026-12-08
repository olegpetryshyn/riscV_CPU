
# automatic end of test riscv arch golden model routine
 
#define RVMODEL_HALT \
  li t0, 1;          \
  la t1, tohost;     \
  sw t0, 0(t1);      \
  self_loop: j self_loop;
