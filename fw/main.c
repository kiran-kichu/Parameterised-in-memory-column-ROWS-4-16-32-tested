// main.c - same matrix-vector multiply two ways: CPU only, and with the CIM macro
#define ROWS 16
#define OUTS 4

#define DEBUG_CHAR (*(volatile unsigned *)0x10000000)
#define CIM_BASE   0x30000000
#define CIM_CTRL   (*(volatile unsigned *)(CIM_BASE + 0x000))
#define CIM_STATUS (*(volatile unsigned *)(CIM_BASE + 0x004))
#define CIM_X(r)   (*(volatile unsigned *)(CIM_BASE + 0x040 + 4*(r)))
#define CIM_W(n)   (*(volatile unsigned *)(CIM_BASE + 0x100 + 4*(n)))
#define CIM_Y(o)   (*(volatile unsigned *)(CIM_BASE + 0x200 + 4*(o)))

void print_str(const char *s) { while (*s) DEBUG_CHAR = *s++; }
void print_num(unsigned n) {
  char buf[11]; int i = 0;
  if (n == 0) { DEBUG_CHAR = '0'; return; }
  while (n) { buf[i++] = '0' + n % 10; n /= 10; }
  while (i) DEBUG_CHAR = buf[--i];
}

static inline unsigned cycles(void) {
  unsigned c; asm volatile ("rdcycle %0" : "=r"(c)); return c;
}

unsigned char x[ROWS];
unsigned char w[ROWS][OUTS];
unsigned y_cpu[OUTS], y_cim[OUTS];

int main(void) {
  int r, o;
  for (r = 0; r < ROWS; r++) {                       // test numbers
    x[r] = (r * 37 + 11) & 0xFF;
    for (o = 0; o < OUTS; o++) w[r][o] = (r * 13 + o * 71 + 5) & 0xFF;
  }

  // 1) CPU only
  unsigned t0 = cycles();
  for (o = 0; o < OUTS; o++) {
    unsigned sum = 0;
    for (r = 0; r < ROWS; r++) sum += x[r] * w[r][o];
    y_cpu[o] = sum;
  }
  unsigned t_cpu = cycles() - t0;

  // 2) in-memory macro
  t0 = cycles();
  for (r = 0; r < ROWS; r++)                         // weights (once per layer)
    for (o = 0; o < OUTS; o++) CIM_W(r * OUTS + o) = w[r][o];
  unsigned t_w = cycles() - t0;

  t0 = cycles();
  for (r = 0; r < ROWS; r++) CIM_X(r) = x[r];        // inputs
  CIM_CTRL = 1;                                      // start
  while (CIM_STATUS == 0) ;                          // wait
  for (o = 0; o < OUTS; o++) y_cim[o] = CIM_Y(o);    // results
  unsigned t_cim = cycles() - t0;

  // check and report
  int ok = 1;
  for (o = 0; o < OUTS; o++) {
    print_str("y"); print_num(o);
    print_str("  cpu="); print_num(y_cpu[o]);
    print_str("  cim="); print_num(y_cim[o]);
    print_str("\n");
    if (y_cpu[o] != y_cim[o]) ok = 0;
  }
  print_str(ok ? "RESULT: PASS\n" : "RESULT: FAIL\n");
  print_str("CPU only cycles:          "); print_num(t_cpu); print_str("\n");
  print_str("CIM cycles (weights load):"); print_num(t_w);   print_str("\n");
  print_str("CIM cycles (compute):     "); print_num(t_cim); print_str("\n");
  return 0;
}
