// main.c - runs on the real chip: CPU-only vs in-memory macro, result over UART
#define ROWS 16
#define OUTS 4

#define UART_DIV  (*(volatile unsigned *)0x02000004)
#define UART_DATA (*(volatile unsigned *)0x02000008)

#define CIM_BASE   0x03000000
#define CIM_CTRL   (*(volatile unsigned *)(CIM_BASE + 0x000))
#define CIM_STATUS (*(volatile unsigned *)(CIM_BASE + 0x004))
#define CIM_X(r)   (*(volatile unsigned *)(CIM_BASE + 0x040 + 4*(r)))
#define CIM_W(n)   (*(volatile unsigned *)(CIM_BASE + 0x100 + 4*(n)))
#define CIM_Y(o)   (*(volatile unsigned *)(CIM_BASE + 0x200 + 4*(o)))

void putc_(char c) { UART_DATA = c; }
void print_str(const char *s) { while (*s) putc_(*s++); }
void print_num(unsigned n) {
  char buf[11]; int i = 0;
  if (n == 0) { putc_('0'); return; }
  while (n) { buf[i++] = '0' + n % 10; n /= 10; }
  while (i) putc_(buf[--i]);
}
static inline unsigned cycles(void) {
  unsigned c; asm volatile ("rdcycle %0" : "=r"(c)); return c;
}

unsigned char x[ROWS];
unsigned char w[ROWS][OUTS];
unsigned y_cpu[OUTS], y_cim[OUTS];

int main(void) {
  int r, o;
  UART_DIV = 217;                  // 25 MHz / 115200 baud

  print_str("\nSMACD CIM chip booted\n");

  for (r = 0; r < ROWS; r++) {
    x[r] = (r * 37 + 11) & 0xFF;
    for (o = 0; o < OUTS; o++) w[r][o] = (r * 13 + o * 71 + 5) & 0xFF;
  }

  unsigned t0 = cycles();          // 1) CPU only
  for (o = 0; o < OUTS; o++) {
    unsigned sum = 0;
    for (r = 0; r < ROWS; r++) sum += x[r] * w[r][o];
    y_cpu[o] = sum;
  }
  unsigned t_cpu = cycles() - t0;

  for (r = 0; r < ROWS; r++)       // 2) CIM: load weights once
    for (o = 0; o < OUTS; o++) CIM_W(r * OUTS + o) = w[r][o];
  t0 = cycles();
  for (r = 0; r < ROWS; r++) CIM_X(r) = x[r];
  CIM_CTRL = 1;
  while (CIM_STATUS == 0) ;
  for (o = 0; o < OUTS; o++) y_cim[o] = CIM_Y(o);
  unsigned t_cim = cycles() - t0;

  int ok = 1;
  for (o = 0; o < OUTS; o++) {
    print_str("y"); print_num(o);
    print_str(" cpu="); print_num(y_cpu[o]);
    print_str(" cim="); print_num(y_cim[o]);
    print_str("\n");
    if (y_cpu[o] != y_cim[o]) ok = 0;
  }
  print_str(ok ? "RESULT: PASS\n" : "RESULT: FAIL\n");
  print_str("cycles cpu="); print_num(t_cpu);
  print_str(" cim=");        print_num(t_cim);
  print_str("\nDONE\n");
  return 0;
}
