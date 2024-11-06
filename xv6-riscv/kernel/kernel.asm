
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	00008117          	auipc	sp,0x8
    80000004:	95010113          	add	sp,sp,-1712 # 80007950 <stack0>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	add	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	04a000ef          	jal	80000060 <start>

000000008000001a <spin>:
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	add	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	add	s0,sp,16
#define MIE_STIE (1L << 5)  // supervisor timer
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000022:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80000026:	0207e793          	or	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002a:	30479073          	csrw	mie,a5
// Machine Environment Configuration Register
static inline uint64
r_menvcfg()
{
  uint64 x;
  asm volatile("csrr %0, menvcfg" : "=r" (x) );
    8000002e:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000032:	577d                	li	a4,-1
    80000034:	177e                	sll	a4,a4,0x3f
    80000036:	8fd9                	or	a5,a5,a4
}

static inline void 
w_menvcfg(uint64 x)
{
  asm volatile("csrw menvcfg, %0" : : "r" (x));
    80000038:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003c:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000040:	0027e793          	or	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000044:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    80000048:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    8000004c:	000f4737          	lui	a4,0xf4
    80000050:	24070713          	add	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000054:	97ba                	add	a5,a5,a4
  asm volatile("csrw stimecmp, %0" : : "r" (x));
    80000056:	14d79073          	csrw	stimecmp,a5
}
    8000005a:	6422                	ld	s0,8(sp)
    8000005c:	0141                	add	sp,sp,16
    8000005e:	8082                	ret

0000000080000060 <start>:
{
    80000060:	1141                	add	sp,sp,-16
    80000062:	e406                	sd	ra,8(sp)
    80000064:	e022                	sd	s0,0(sp)
    80000066:	0800                	add	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000068:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000006c:	7779                	lui	a4,0xffffe
    8000006e:	7ff70713          	add	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffddb7f>
    80000072:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000074:	6705                	lui	a4,0x1
    80000076:	80070713          	add	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    8000007c:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000080:	00001797          	auipc	a5,0x1
    80000084:	d9478793          	add	a5,a5,-620 # 80000e14 <main>
    80000088:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    8000008c:	4781                	li	a5,0
    8000008e:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80000092:	67c1                	lui	a5,0x10
    80000094:	17fd                	add	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80000096:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000009a:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    8000009e:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    800000a2:	2227e793          	or	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    800000a6:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000aa:	57fd                	li	a5,-1
    800000ac:	83a9                	srl	a5,a5,0xa
    800000ae:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000b2:	47bd                	li	a5,15
    800000b4:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000b8:	f65ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000bc:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000c2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c4:	30200073          	mret
}
    800000c8:	60a2                	ld	ra,8(sp)
    800000ca:	6402                	ld	s0,0(sp)
    800000cc:	0141                	add	sp,sp,16
    800000ce:	8082                	ret

00000000800000d0 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d0:	715d                	add	sp,sp,-80
    800000d2:	e486                	sd	ra,72(sp)
    800000d4:	e0a2                	sd	s0,64(sp)
    800000d6:	fc26                	sd	s1,56(sp)
    800000d8:	f84a                	sd	s2,48(sp)
    800000da:	f44e                	sd	s3,40(sp)
    800000dc:	f052                	sd	s4,32(sp)
    800000de:	ec56                	sd	s5,24(sp)
    800000e0:	0880                	add	s0,sp,80
  int i;

  for(i = 0; i < n; i++){
    800000e2:	04c05363          	blez	a2,80000128 <consolewrite+0x58>
    800000e6:	8a2a                	mv	s4,a0
    800000e8:	84ae                	mv	s1,a1
    800000ea:	89b2                	mv	s3,a2
    800000ec:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    800000ee:	5afd                	li	s5,-1
    800000f0:	4685                	li	a3,1
    800000f2:	8626                	mv	a2,s1
    800000f4:	85d2                	mv	a1,s4
    800000f6:	fbf40513          	add	a0,s0,-65
    800000fa:	0a8020ef          	jal	800021a2 <either_copyin>
    800000fe:	01550b63          	beq	a0,s5,80000114 <consolewrite+0x44>
      break;
    uartputc(c);
    80000102:	fbf44503          	lbu	a0,-65(s0)
    80000106:	7e2000ef          	jal	800008e8 <uartputc>
  for(i = 0; i < n; i++){
    8000010a:	2905                	addw	s2,s2,1
    8000010c:	0485                	add	s1,s1,1
    8000010e:	ff2991e3          	bne	s3,s2,800000f0 <consolewrite+0x20>
    80000112:	894e                	mv	s2,s3
  }

  return i;
}
    80000114:	854a                	mv	a0,s2
    80000116:	60a6                	ld	ra,72(sp)
    80000118:	6406                	ld	s0,64(sp)
    8000011a:	74e2                	ld	s1,56(sp)
    8000011c:	7942                	ld	s2,48(sp)
    8000011e:	79a2                	ld	s3,40(sp)
    80000120:	7a02                	ld	s4,32(sp)
    80000122:	6ae2                	ld	s5,24(sp)
    80000124:	6161                	add	sp,sp,80
    80000126:	8082                	ret
  for(i = 0; i < n; i++){
    80000128:	4901                	li	s2,0
    8000012a:	b7ed                	j	80000114 <consolewrite+0x44>

000000008000012c <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000012c:	711d                	add	sp,sp,-96
    8000012e:	ec86                	sd	ra,88(sp)
    80000130:	e8a2                	sd	s0,80(sp)
    80000132:	e4a6                	sd	s1,72(sp)
    80000134:	e0ca                	sd	s2,64(sp)
    80000136:	fc4e                	sd	s3,56(sp)
    80000138:	f852                	sd	s4,48(sp)
    8000013a:	f456                	sd	s5,40(sp)
    8000013c:	f05a                	sd	s6,32(sp)
    8000013e:	ec5e                	sd	s7,24(sp)
    80000140:	1080                	add	s0,sp,96
    80000142:	8aaa                	mv	s5,a0
    80000144:	8a2e                	mv	s4,a1
    80000146:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000148:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000014c:	00010517          	auipc	a0,0x10
    80000150:	80450513          	add	a0,a0,-2044 # 8000f950 <cons>
    80000154:	24d000ef          	jal	80000ba0 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80000158:	0000f497          	auipc	s1,0xf
    8000015c:	7f848493          	add	s1,s1,2040 # 8000f950 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    80000160:	00010917          	auipc	s2,0x10
    80000164:	88890913          	add	s2,s2,-1912 # 8000f9e8 <cons+0x98>
  while(n > 0){
    80000168:	07305a63          	blez	s3,800001dc <consoleread+0xb0>
    while(cons.r == cons.w){
    8000016c:	0984a783          	lw	a5,152(s1)
    80000170:	09c4a703          	lw	a4,156(s1)
    80000174:	02f71163          	bne	a4,a5,80000196 <consoleread+0x6a>
      if(killed(myproc())){
    80000178:	6b8010ef          	jal	80001830 <myproc>
    8000017c:	6b9010ef          	jal	80002034 <killed>
    80000180:	e53d                	bnez	a0,800001ee <consoleread+0xc2>
      sleep(&cons.r, &cons.lock);
    80000182:	85a6                	mv	a1,s1
    80000184:	854a                	mv	a0,s2
    80000186:	477010ef          	jal	80001dfc <sleep>
    while(cons.r == cons.w){
    8000018a:	0984a783          	lw	a5,152(s1)
    8000018e:	09c4a703          	lw	a4,156(s1)
    80000192:	fef703e3          	beq	a4,a5,80000178 <consoleread+0x4c>
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    80000196:	0000f717          	auipc	a4,0xf
    8000019a:	7ba70713          	add	a4,a4,1978 # 8000f950 <cons>
    8000019e:	0017869b          	addw	a3,a5,1
    800001a2:	08d72c23          	sw	a3,152(a4)
    800001a6:	07f7f693          	and	a3,a5,127
    800001aa:	9736                	add	a4,a4,a3
    800001ac:	01874703          	lbu	a4,24(a4)
    800001b0:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    800001b4:	4691                	li	a3,4
    800001b6:	04db8e63          	beq	s7,a3,80000212 <consoleread+0xe6>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    800001ba:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    800001be:	4685                	li	a3,1
    800001c0:	faf40613          	add	a2,s0,-81
    800001c4:	85d2                	mv	a1,s4
    800001c6:	8556                	mv	a0,s5
    800001c8:	791010ef          	jal	80002158 <either_copyout>
    800001cc:	57fd                	li	a5,-1
    800001ce:	00f50763          	beq	a0,a5,800001dc <consoleread+0xb0>
      break;

    dst++;
    800001d2:	0a05                	add	s4,s4,1
    --n;
    800001d4:	39fd                	addw	s3,s3,-1

    if(c == '\n'){
    800001d6:	47a9                	li	a5,10
    800001d8:	f8fb98e3          	bne	s7,a5,80000168 <consoleread+0x3c>
      // a whole line has arrived, return to
      // the user-level read().
      break;
    }
  }
  release(&cons.lock);
    800001dc:	0000f517          	auipc	a0,0xf
    800001e0:	77450513          	add	a0,a0,1908 # 8000f950 <cons>
    800001e4:	255000ef          	jal	80000c38 <release>

  return target - n;
    800001e8:	413b053b          	subw	a0,s6,s3
    800001ec:	a801                	j	800001fc <consoleread+0xd0>
        release(&cons.lock);
    800001ee:	0000f517          	auipc	a0,0xf
    800001f2:	76250513          	add	a0,a0,1890 # 8000f950 <cons>
    800001f6:	243000ef          	jal	80000c38 <release>
        return -1;
    800001fa:	557d                	li	a0,-1
}
    800001fc:	60e6                	ld	ra,88(sp)
    800001fe:	6446                	ld	s0,80(sp)
    80000200:	64a6                	ld	s1,72(sp)
    80000202:	6906                	ld	s2,64(sp)
    80000204:	79e2                	ld	s3,56(sp)
    80000206:	7a42                	ld	s4,48(sp)
    80000208:	7aa2                	ld	s5,40(sp)
    8000020a:	7b02                	ld	s6,32(sp)
    8000020c:	6be2                	ld	s7,24(sp)
    8000020e:	6125                	add	sp,sp,96
    80000210:	8082                	ret
      if(n < target){
    80000212:	0009871b          	sext.w	a4,s3
    80000216:	fd6773e3          	bgeu	a4,s6,800001dc <consoleread+0xb0>
        cons.r--;
    8000021a:	0000f717          	auipc	a4,0xf
    8000021e:	7cf72723          	sw	a5,1998(a4) # 8000f9e8 <cons+0x98>
    80000222:	bf6d                	j	800001dc <consoleread+0xb0>

0000000080000224 <consputc>:
{
    80000224:	1141                	add	sp,sp,-16
    80000226:	e406                	sd	ra,8(sp)
    80000228:	e022                	sd	s0,0(sp)
    8000022a:	0800                	add	s0,sp,16
  if(c == BACKSPACE){
    8000022c:	10000793          	li	a5,256
    80000230:	00f50863          	beq	a0,a5,80000240 <consputc+0x1c>
    uartputc_sync(c);
    80000234:	5de000ef          	jal	80000812 <uartputc_sync>
}
    80000238:	60a2                	ld	ra,8(sp)
    8000023a:	6402                	ld	s0,0(sp)
    8000023c:	0141                	add	sp,sp,16
    8000023e:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80000240:	4521                	li	a0,8
    80000242:	5d0000ef          	jal	80000812 <uartputc_sync>
    80000246:	02000513          	li	a0,32
    8000024a:	5c8000ef          	jal	80000812 <uartputc_sync>
    8000024e:	4521                	li	a0,8
    80000250:	5c2000ef          	jal	80000812 <uartputc_sync>
    80000254:	b7d5                	j	80000238 <consputc+0x14>

0000000080000256 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    80000256:	1101                	add	sp,sp,-32
    80000258:	ec06                	sd	ra,24(sp)
    8000025a:	e822                	sd	s0,16(sp)
    8000025c:	e426                	sd	s1,8(sp)
    8000025e:	e04a                	sd	s2,0(sp)
    80000260:	1000                	add	s0,sp,32
    80000262:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    80000264:	0000f517          	auipc	a0,0xf
    80000268:	6ec50513          	add	a0,a0,1772 # 8000f950 <cons>
    8000026c:	135000ef          	jal	80000ba0 <acquire>

  switch(c){
    80000270:	47d5                	li	a5,21
    80000272:	0af48063          	beq	s1,a5,80000312 <consoleintr+0xbc>
    80000276:	0297c663          	blt	a5,s1,800002a2 <consoleintr+0x4c>
    8000027a:	47a1                	li	a5,8
    8000027c:	0cf48f63          	beq	s1,a5,8000035a <consoleintr+0x104>
    80000280:	47c1                	li	a5,16
    80000282:	10f49063          	bne	s1,a5,80000382 <consoleintr+0x12c>
  case C('P'):  // Print process list.
    procdump();
    80000286:	767010ef          	jal	800021ec <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    8000028a:	0000f517          	auipc	a0,0xf
    8000028e:	6c650513          	add	a0,a0,1734 # 8000f950 <cons>
    80000292:	1a7000ef          	jal	80000c38 <release>
}
    80000296:	60e2                	ld	ra,24(sp)
    80000298:	6442                	ld	s0,16(sp)
    8000029a:	64a2                	ld	s1,8(sp)
    8000029c:	6902                	ld	s2,0(sp)
    8000029e:	6105                	add	sp,sp,32
    800002a0:	8082                	ret
  switch(c){
    800002a2:	07f00793          	li	a5,127
    800002a6:	0af48a63          	beq	s1,a5,8000035a <consoleintr+0x104>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800002aa:	0000f717          	auipc	a4,0xf
    800002ae:	6a670713          	add	a4,a4,1702 # 8000f950 <cons>
    800002b2:	0a072783          	lw	a5,160(a4)
    800002b6:	09872703          	lw	a4,152(a4)
    800002ba:	9f99                	subw	a5,a5,a4
    800002bc:	07f00713          	li	a4,127
    800002c0:	fcf765e3          	bltu	a4,a5,8000028a <consoleintr+0x34>
      c = (c == '\r') ? '\n' : c;
    800002c4:	47b5                	li	a5,13
    800002c6:	0cf48163          	beq	s1,a5,80000388 <consoleintr+0x132>
      consputc(c);
    800002ca:	8526                	mv	a0,s1
    800002cc:	f59ff0ef          	jal	80000224 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800002d0:	0000f797          	auipc	a5,0xf
    800002d4:	68078793          	add	a5,a5,1664 # 8000f950 <cons>
    800002d8:	0a07a683          	lw	a3,160(a5)
    800002dc:	0016871b          	addw	a4,a3,1
    800002e0:	0007061b          	sext.w	a2,a4
    800002e4:	0ae7a023          	sw	a4,160(a5)
    800002e8:	07f6f693          	and	a3,a3,127
    800002ec:	97b6                	add	a5,a5,a3
    800002ee:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    800002f2:	47a9                	li	a5,10
    800002f4:	0af48f63          	beq	s1,a5,800003b2 <consoleintr+0x15c>
    800002f8:	4791                	li	a5,4
    800002fa:	0af48c63          	beq	s1,a5,800003b2 <consoleintr+0x15c>
    800002fe:	0000f797          	auipc	a5,0xf
    80000302:	6ea7a783          	lw	a5,1770(a5) # 8000f9e8 <cons+0x98>
    80000306:	9f1d                	subw	a4,a4,a5
    80000308:	08000793          	li	a5,128
    8000030c:	f6f71fe3          	bne	a4,a5,8000028a <consoleintr+0x34>
    80000310:	a04d                	j	800003b2 <consoleintr+0x15c>
    while(cons.e != cons.w &&
    80000312:	0000f717          	auipc	a4,0xf
    80000316:	63e70713          	add	a4,a4,1598 # 8000f950 <cons>
    8000031a:	0a072783          	lw	a5,160(a4)
    8000031e:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000322:	0000f497          	auipc	s1,0xf
    80000326:	62e48493          	add	s1,s1,1582 # 8000f950 <cons>
    while(cons.e != cons.w &&
    8000032a:	4929                	li	s2,10
    8000032c:	f4f70fe3          	beq	a4,a5,8000028a <consoleintr+0x34>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000330:	37fd                	addw	a5,a5,-1
    80000332:	07f7f713          	and	a4,a5,127
    80000336:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    80000338:	01874703          	lbu	a4,24(a4)
    8000033c:	f52707e3          	beq	a4,s2,8000028a <consoleintr+0x34>
      cons.e--;
    80000340:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80000344:	10000513          	li	a0,256
    80000348:	eddff0ef          	jal	80000224 <consputc>
    while(cons.e != cons.w &&
    8000034c:	0a04a783          	lw	a5,160(s1)
    80000350:	09c4a703          	lw	a4,156(s1)
    80000354:	fcf71ee3          	bne	a4,a5,80000330 <consoleintr+0xda>
    80000358:	bf0d                	j	8000028a <consoleintr+0x34>
    if(cons.e != cons.w){
    8000035a:	0000f717          	auipc	a4,0xf
    8000035e:	5f670713          	add	a4,a4,1526 # 8000f950 <cons>
    80000362:	0a072783          	lw	a5,160(a4)
    80000366:	09c72703          	lw	a4,156(a4)
    8000036a:	f2f700e3          	beq	a4,a5,8000028a <consoleintr+0x34>
      cons.e--;
    8000036e:	37fd                	addw	a5,a5,-1
    80000370:	0000f717          	auipc	a4,0xf
    80000374:	68f72023          	sw	a5,1664(a4) # 8000f9f0 <cons+0xa0>
      consputc(BACKSPACE);
    80000378:	10000513          	li	a0,256
    8000037c:	ea9ff0ef          	jal	80000224 <consputc>
    80000380:	b729                	j	8000028a <consoleintr+0x34>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    80000382:	f00484e3          	beqz	s1,8000028a <consoleintr+0x34>
    80000386:	b715                	j	800002aa <consoleintr+0x54>
      consputc(c);
    80000388:	4529                	li	a0,10
    8000038a:	e9bff0ef          	jal	80000224 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    8000038e:	0000f797          	auipc	a5,0xf
    80000392:	5c278793          	add	a5,a5,1474 # 8000f950 <cons>
    80000396:	0a07a703          	lw	a4,160(a5)
    8000039a:	0017069b          	addw	a3,a4,1
    8000039e:	0006861b          	sext.w	a2,a3
    800003a2:	0ad7a023          	sw	a3,160(a5)
    800003a6:	07f77713          	and	a4,a4,127
    800003aa:	97ba                	add	a5,a5,a4
    800003ac:	4729                	li	a4,10
    800003ae:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    800003b2:	0000f797          	auipc	a5,0xf
    800003b6:	62c7ad23          	sw	a2,1594(a5) # 8000f9ec <cons+0x9c>
        wakeup(&cons.r);
    800003ba:	0000f517          	auipc	a0,0xf
    800003be:	62e50513          	add	a0,a0,1582 # 8000f9e8 <cons+0x98>
    800003c2:	287010ef          	jal	80001e48 <wakeup>
    800003c6:	b5d1                	j	8000028a <consoleintr+0x34>

00000000800003c8 <consoleinit>:

void
consoleinit(void)
{
    800003c8:	1141                	add	sp,sp,-16
    800003ca:	e406                	sd	ra,8(sp)
    800003cc:	e022                	sd	s0,0(sp)
    800003ce:	0800                	add	s0,sp,16
  initlock(&cons.lock, "cons");
    800003d0:	00007597          	auipc	a1,0x7
    800003d4:	c4058593          	add	a1,a1,-960 # 80007010 <etext+0x10>
    800003d8:	0000f517          	auipc	a0,0xf
    800003dc:	57850513          	add	a0,a0,1400 # 8000f950 <cons>
    800003e0:	740000ef          	jal	80000b20 <initlock>

  uartinit();
    800003e4:	3e2000ef          	jal	800007c6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    800003e8:	0001f797          	auipc	a5,0x1f
    800003ec:	70078793          	add	a5,a5,1792 # 8001fae8 <devsw>
    800003f0:	00000717          	auipc	a4,0x0
    800003f4:	d3c70713          	add	a4,a4,-708 # 8000012c <consoleread>
    800003f8:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    800003fa:	00000717          	auipc	a4,0x0
    800003fe:	cd670713          	add	a4,a4,-810 # 800000d0 <consolewrite>
    80000402:	ef98                	sd	a4,24(a5)
}
    80000404:	60a2                	ld	ra,8(sp)
    80000406:	6402                	ld	s0,0(sp)
    80000408:	0141                	add	sp,sp,16
    8000040a:	8082                	ret

000000008000040c <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    8000040c:	7179                	add	sp,sp,-48
    8000040e:	f406                	sd	ra,40(sp)
    80000410:	f022                	sd	s0,32(sp)
    80000412:	ec26                	sd	s1,24(sp)
    80000414:	e84a                	sd	s2,16(sp)
    80000416:	1800                	add	s0,sp,48
  char buf[16];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    80000418:	c219                	beqz	a2,8000041e <printint+0x12>
    8000041a:	06054e63          	bltz	a0,80000496 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    8000041e:	4881                	li	a7,0
    80000420:	fd040693          	add	a3,s0,-48

  i = 0;
    80000424:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    80000426:	00007617          	auipc	a2,0x7
    8000042a:	c1260613          	add	a2,a2,-1006 # 80007038 <digits>
    8000042e:	883e                	mv	a6,a5
    80000430:	2785                	addw	a5,a5,1
    80000432:	02b57733          	remu	a4,a0,a1
    80000436:	9732                	add	a4,a4,a2
    80000438:	00074703          	lbu	a4,0(a4)
    8000043c:	00e68023          	sb	a4,0(a3)
  } while((x /= base) != 0);
    80000440:	872a                	mv	a4,a0
    80000442:	02b55533          	divu	a0,a0,a1
    80000446:	0685                	add	a3,a3,1
    80000448:	feb773e3          	bgeu	a4,a1,8000042e <printint+0x22>

  if(sign)
    8000044c:	00088a63          	beqz	a7,80000460 <printint+0x54>
    buf[i++] = '-';
    80000450:	1781                	add	a5,a5,-32
    80000452:	97a2                	add	a5,a5,s0
    80000454:	02d00713          	li	a4,45
    80000458:	fee78823          	sb	a4,-16(a5)
    8000045c:	0028079b          	addw	a5,a6,2

  while(--i >= 0)
    80000460:	02f05563          	blez	a5,8000048a <printint+0x7e>
    80000464:	fd040713          	add	a4,s0,-48
    80000468:	00f704b3          	add	s1,a4,a5
    8000046c:	fff70913          	add	s2,a4,-1
    80000470:	993e                	add	s2,s2,a5
    80000472:	37fd                	addw	a5,a5,-1
    80000474:	1782                	sll	a5,a5,0x20
    80000476:	9381                	srl	a5,a5,0x20
    80000478:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    8000047c:	fff4c503          	lbu	a0,-1(s1)
    80000480:	da5ff0ef          	jal	80000224 <consputc>
  while(--i >= 0)
    80000484:	14fd                	add	s1,s1,-1
    80000486:	ff249be3          	bne	s1,s2,8000047c <printint+0x70>
}
    8000048a:	70a2                	ld	ra,40(sp)
    8000048c:	7402                	ld	s0,32(sp)
    8000048e:	64e2                	ld	s1,24(sp)
    80000490:	6942                	ld	s2,16(sp)
    80000492:	6145                	add	sp,sp,48
    80000494:	8082                	ret
    x = -xx;
    80000496:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    8000049a:	4885                	li	a7,1
    x = -xx;
    8000049c:	b751                	j	80000420 <printint+0x14>

000000008000049e <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    8000049e:	7155                	add	sp,sp,-208
    800004a0:	e506                	sd	ra,136(sp)
    800004a2:	e122                	sd	s0,128(sp)
    800004a4:	fca6                	sd	s1,120(sp)
    800004a6:	f8ca                	sd	s2,112(sp)
    800004a8:	f4ce                	sd	s3,104(sp)
    800004aa:	f0d2                	sd	s4,96(sp)
    800004ac:	ecd6                	sd	s5,88(sp)
    800004ae:	e8da                	sd	s6,80(sp)
    800004b0:	e4de                	sd	s7,72(sp)
    800004b2:	e0e2                	sd	s8,64(sp)
    800004b4:	fc66                	sd	s9,56(sp)
    800004b6:	f86a                	sd	s10,48(sp)
    800004b8:	f46e                	sd	s11,40(sp)
    800004ba:	0900                	add	s0,sp,144
    800004bc:	8a2a                	mv	s4,a0
    800004be:	e40c                	sd	a1,8(s0)
    800004c0:	e810                	sd	a2,16(s0)
    800004c2:	ec14                	sd	a3,24(s0)
    800004c4:	f018                	sd	a4,32(s0)
    800004c6:	f41c                	sd	a5,40(s0)
    800004c8:	03043823          	sd	a6,48(s0)
    800004cc:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2, locking;
  char *s;

  locking = pr.locking;
    800004d0:	0000f797          	auipc	a5,0xf
    800004d4:	5407a783          	lw	a5,1344(a5) # 8000fa10 <pr+0x18>
    800004d8:	f6f43c23          	sd	a5,-136(s0)
  if(locking)
    800004dc:	e79d                	bnez	a5,8000050a <printf+0x6c>
    acquire(&pr.lock);

  va_start(ap, fmt);
    800004de:	00840793          	add	a5,s0,8
    800004e2:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    800004e6:	00054503          	lbu	a0,0(a0)
    800004ea:	24050a63          	beqz	a0,8000073e <printf+0x2a0>
    800004ee:	4981                	li	s3,0
    if(cx != '%'){
    800004f0:	02500a93          	li	s5,37
    i++;
    c0 = fmt[i+0] & 0xff;
    c1 = c2 = 0;
    if(c0) c1 = fmt[i+1] & 0xff;
    if(c1) c2 = fmt[i+2] & 0xff;
    if(c0 == 'd'){
    800004f4:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if(c0 == 'l' && c1 == 'd'){
    800004f8:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    800004fc:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    80000500:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    80000504:	07000d93          	li	s11,112
    80000508:	a081                	j	80000548 <printf+0xaa>
    acquire(&pr.lock);
    8000050a:	0000f517          	auipc	a0,0xf
    8000050e:	4ee50513          	add	a0,a0,1262 # 8000f9f8 <pr>
    80000512:	68e000ef          	jal	80000ba0 <acquire>
  va_start(ap, fmt);
    80000516:	00840793          	add	a5,s0,8
    8000051a:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000051e:	000a4503          	lbu	a0,0(s4)
    80000522:	f571                	bnez	a0,800004ee <printf+0x50>
#endif
  }
  va_end(ap);

  if(locking)
    release(&pr.lock);
    80000524:	0000f517          	auipc	a0,0xf
    80000528:	4d450513          	add	a0,a0,1236 # 8000f9f8 <pr>
    8000052c:	70c000ef          	jal	80000c38 <release>
    80000530:	a439                	j	8000073e <printf+0x2a0>
      consputc(cx);
    80000532:	cf3ff0ef          	jal	80000224 <consputc>
      continue;
    80000536:	84ce                	mv	s1,s3
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000538:	0014899b          	addw	s3,s1,1
    8000053c:	013a07b3          	add	a5,s4,s3
    80000540:	0007c503          	lbu	a0,0(a5)
    80000544:	1e050963          	beqz	a0,80000736 <printf+0x298>
    if(cx != '%'){
    80000548:	ff5515e3          	bne	a0,s5,80000532 <printf+0x94>
    i++;
    8000054c:	0019849b          	addw	s1,s3,1
    c0 = fmt[i+0] & 0xff;
    80000550:	009a07b3          	add	a5,s4,s1
    80000554:	0007c903          	lbu	s2,0(a5)
    if(c0) c1 = fmt[i+1] & 0xff;
    80000558:	1c090f63          	beqz	s2,80000736 <printf+0x298>
    8000055c:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    80000560:	86be                	mv	a3,a5
    if(c1) c2 = fmt[i+2] & 0xff;
    80000562:	c789                	beqz	a5,8000056c <printf+0xce>
    80000564:	009a0733          	add	a4,s4,s1
    80000568:	00274683          	lbu	a3,2(a4)
    if(c0 == 'd'){
    8000056c:	03690763          	beq	s2,s6,8000059a <printf+0xfc>
    } else if(c0 == 'l' && c1 == 'd'){
    80000570:	05890163          	beq	s2,s8,800005b2 <printf+0x114>
    } else if(c0 == 'u'){
    80000574:	0d990b63          	beq	s2,s9,8000064a <printf+0x1ac>
    } else if(c0 == 'x'){
    80000578:	13a90163          	beq	s2,s10,8000069a <printf+0x1fc>
    } else if(c0 == 'p'){
    8000057c:	13b90b63          	beq	s2,s11,800006b2 <printf+0x214>
    } else if(c0 == 's'){
    80000580:	07300793          	li	a5,115
    80000584:	16f90863          	beq	s2,a5,800006f4 <printf+0x256>
    } else if(c0 == '%'){
    80000588:	1b590263          	beq	s2,s5,8000072c <printf+0x28e>
      consputc('%');
    8000058c:	8556                	mv	a0,s5
    8000058e:	c97ff0ef          	jal	80000224 <consputc>
      consputc(c0);
    80000592:	854a                	mv	a0,s2
    80000594:	c91ff0ef          	jal	80000224 <consputc>
    80000598:	b745                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, int), 10, 1);
    8000059a:	f8843783          	ld	a5,-120(s0)
    8000059e:	00878713          	add	a4,a5,8
    800005a2:	f8e43423          	sd	a4,-120(s0)
    800005a6:	4605                	li	a2,1
    800005a8:	45a9                	li	a1,10
    800005aa:	4388                	lw	a0,0(a5)
    800005ac:	e61ff0ef          	jal	8000040c <printint>
    800005b0:	b761                	j	80000538 <printf+0x9a>
    } else if(c0 == 'l' && c1 == 'd'){
    800005b2:	03678663          	beq	a5,s6,800005de <printf+0x140>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800005b6:	05878263          	beq	a5,s8,800005fa <printf+0x15c>
    } else if(c0 == 'l' && c1 == 'u'){
    800005ba:	0b978463          	beq	a5,s9,80000662 <printf+0x1c4>
    } else if(c0 == 'l' && c1 == 'x'){
    800005be:	fda797e3          	bne	a5,s10,8000058c <printf+0xee>
      printint(va_arg(ap, uint64), 16, 0);
    800005c2:	f8843783          	ld	a5,-120(s0)
    800005c6:	00878713          	add	a4,a5,8
    800005ca:	f8e43423          	sd	a4,-120(s0)
    800005ce:	4601                	li	a2,0
    800005d0:	45c1                	li	a1,16
    800005d2:	6388                	ld	a0,0(a5)
    800005d4:	e39ff0ef          	jal	8000040c <printint>
      i += 1;
    800005d8:	0029849b          	addw	s1,s3,2
    800005dc:	bfb1                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, uint64), 10, 1);
    800005de:	f8843783          	ld	a5,-120(s0)
    800005e2:	00878713          	add	a4,a5,8
    800005e6:	f8e43423          	sd	a4,-120(s0)
    800005ea:	4605                	li	a2,1
    800005ec:	45a9                	li	a1,10
    800005ee:	6388                	ld	a0,0(a5)
    800005f0:	e1dff0ef          	jal	8000040c <printint>
      i += 1;
    800005f4:	0029849b          	addw	s1,s3,2
    800005f8:	b781                	j	80000538 <printf+0x9a>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800005fa:	06400793          	li	a5,100
    800005fe:	02f68863          	beq	a3,a5,8000062e <printf+0x190>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    80000602:	07500793          	li	a5,117
    80000606:	06f68c63          	beq	a3,a5,8000067e <printf+0x1e0>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    8000060a:	07800793          	li	a5,120
    8000060e:	f6f69fe3          	bne	a3,a5,8000058c <printf+0xee>
      printint(va_arg(ap, uint64), 16, 0);
    80000612:	f8843783          	ld	a5,-120(s0)
    80000616:	00878713          	add	a4,a5,8
    8000061a:	f8e43423          	sd	a4,-120(s0)
    8000061e:	4601                	li	a2,0
    80000620:	45c1                	li	a1,16
    80000622:	6388                	ld	a0,0(a5)
    80000624:	de9ff0ef          	jal	8000040c <printint>
      i += 2;
    80000628:	0039849b          	addw	s1,s3,3
    8000062c:	b731                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, uint64), 10, 1);
    8000062e:	f8843783          	ld	a5,-120(s0)
    80000632:	00878713          	add	a4,a5,8
    80000636:	f8e43423          	sd	a4,-120(s0)
    8000063a:	4605                	li	a2,1
    8000063c:	45a9                	li	a1,10
    8000063e:	6388                	ld	a0,0(a5)
    80000640:	dcdff0ef          	jal	8000040c <printint>
      i += 2;
    80000644:	0039849b          	addw	s1,s3,3
    80000648:	bdc5                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, int), 10, 0);
    8000064a:	f8843783          	ld	a5,-120(s0)
    8000064e:	00878713          	add	a4,a5,8
    80000652:	f8e43423          	sd	a4,-120(s0)
    80000656:	4601                	li	a2,0
    80000658:	45a9                	li	a1,10
    8000065a:	4388                	lw	a0,0(a5)
    8000065c:	db1ff0ef          	jal	8000040c <printint>
    80000660:	bde1                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, uint64), 10, 0);
    80000662:	f8843783          	ld	a5,-120(s0)
    80000666:	00878713          	add	a4,a5,8
    8000066a:	f8e43423          	sd	a4,-120(s0)
    8000066e:	4601                	li	a2,0
    80000670:	45a9                	li	a1,10
    80000672:	6388                	ld	a0,0(a5)
    80000674:	d99ff0ef          	jal	8000040c <printint>
      i += 1;
    80000678:	0029849b          	addw	s1,s3,2
    8000067c:	bd75                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, uint64), 10, 0);
    8000067e:	f8843783          	ld	a5,-120(s0)
    80000682:	00878713          	add	a4,a5,8
    80000686:	f8e43423          	sd	a4,-120(s0)
    8000068a:	4601                	li	a2,0
    8000068c:	45a9                	li	a1,10
    8000068e:	6388                	ld	a0,0(a5)
    80000690:	d7dff0ef          	jal	8000040c <printint>
      i += 2;
    80000694:	0039849b          	addw	s1,s3,3
    80000698:	b545                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, int), 16, 0);
    8000069a:	f8843783          	ld	a5,-120(s0)
    8000069e:	00878713          	add	a4,a5,8
    800006a2:	f8e43423          	sd	a4,-120(s0)
    800006a6:	4601                	li	a2,0
    800006a8:	45c1                	li	a1,16
    800006aa:	4388                	lw	a0,0(a5)
    800006ac:	d61ff0ef          	jal	8000040c <printint>
    800006b0:	b561                	j	80000538 <printf+0x9a>
      printptr(va_arg(ap, uint64));
    800006b2:	f8843783          	ld	a5,-120(s0)
    800006b6:	00878713          	add	a4,a5,8
    800006ba:	f8e43423          	sd	a4,-120(s0)
    800006be:	0007b983          	ld	s3,0(a5)
  consputc('0');
    800006c2:	03000513          	li	a0,48
    800006c6:	b5fff0ef          	jal	80000224 <consputc>
  consputc('x');
    800006ca:	07800513          	li	a0,120
    800006ce:	b57ff0ef          	jal	80000224 <consputc>
    800006d2:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006d4:	00007b97          	auipc	s7,0x7
    800006d8:	964b8b93          	add	s7,s7,-1692 # 80007038 <digits>
    800006dc:	03c9d793          	srl	a5,s3,0x3c
    800006e0:	97de                	add	a5,a5,s7
    800006e2:	0007c503          	lbu	a0,0(a5)
    800006e6:	b3fff0ef          	jal	80000224 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006ea:	0992                	sll	s3,s3,0x4
    800006ec:	397d                	addw	s2,s2,-1
    800006ee:	fe0917e3          	bnez	s2,800006dc <printf+0x23e>
    800006f2:	b599                	j	80000538 <printf+0x9a>
      if((s = va_arg(ap, char*)) == 0)
    800006f4:	f8843783          	ld	a5,-120(s0)
    800006f8:	00878713          	add	a4,a5,8
    800006fc:	f8e43423          	sd	a4,-120(s0)
    80000700:	0007b903          	ld	s2,0(a5)
    80000704:	00090d63          	beqz	s2,8000071e <printf+0x280>
      for(; *s; s++)
    80000708:	00094503          	lbu	a0,0(s2)
    8000070c:	e20506e3          	beqz	a0,80000538 <printf+0x9a>
        consputc(*s);
    80000710:	b15ff0ef          	jal	80000224 <consputc>
      for(; *s; s++)
    80000714:	0905                	add	s2,s2,1
    80000716:	00094503          	lbu	a0,0(s2)
    8000071a:	f97d                	bnez	a0,80000710 <printf+0x272>
    8000071c:	bd31                	j	80000538 <printf+0x9a>
        s = "(null)";
    8000071e:	00007917          	auipc	s2,0x7
    80000722:	8fa90913          	add	s2,s2,-1798 # 80007018 <etext+0x18>
      for(; *s; s++)
    80000726:	02800513          	li	a0,40
    8000072a:	b7dd                	j	80000710 <printf+0x272>
      consputc('%');
    8000072c:	02500513          	li	a0,37
    80000730:	af5ff0ef          	jal	80000224 <consputc>
    80000734:	b511                	j	80000538 <printf+0x9a>
  if(locking)
    80000736:	f7843783          	ld	a5,-136(s0)
    8000073a:	de0795e3          	bnez	a5,80000524 <printf+0x86>

  return 0;
}
    8000073e:	4501                	li	a0,0
    80000740:	60aa                	ld	ra,136(sp)
    80000742:	640a                	ld	s0,128(sp)
    80000744:	74e6                	ld	s1,120(sp)
    80000746:	7946                	ld	s2,112(sp)
    80000748:	79a6                	ld	s3,104(sp)
    8000074a:	7a06                	ld	s4,96(sp)
    8000074c:	6ae6                	ld	s5,88(sp)
    8000074e:	6b46                	ld	s6,80(sp)
    80000750:	6ba6                	ld	s7,72(sp)
    80000752:	6c06                	ld	s8,64(sp)
    80000754:	7ce2                	ld	s9,56(sp)
    80000756:	7d42                	ld	s10,48(sp)
    80000758:	7da2                	ld	s11,40(sp)
    8000075a:	6169                	add	sp,sp,208
    8000075c:	8082                	ret

000000008000075e <panic>:

void
panic(char *s)
{
    8000075e:	1101                	add	sp,sp,-32
    80000760:	ec06                	sd	ra,24(sp)
    80000762:	e822                	sd	s0,16(sp)
    80000764:	e426                	sd	s1,8(sp)
    80000766:	1000                	add	s0,sp,32
    80000768:	84aa                	mv	s1,a0
  pr.locking = 0;
    8000076a:	0000f797          	auipc	a5,0xf
    8000076e:	2a07a323          	sw	zero,678(a5) # 8000fa10 <pr+0x18>
  printf("panic: ");
    80000772:	00007517          	auipc	a0,0x7
    80000776:	8ae50513          	add	a0,a0,-1874 # 80007020 <etext+0x20>
    8000077a:	d25ff0ef          	jal	8000049e <printf>
  printf("%s\n", s);
    8000077e:	85a6                	mv	a1,s1
    80000780:	00007517          	auipc	a0,0x7
    80000784:	8a850513          	add	a0,a0,-1880 # 80007028 <etext+0x28>
    80000788:	d17ff0ef          	jal	8000049e <printf>
  panicked = 1; // freeze uart output from other CPUs
    8000078c:	4785                	li	a5,1
    8000078e:	00007717          	auipc	a4,0x7
    80000792:	18f72123          	sw	a5,386(a4) # 80007910 <panicked>
  for(;;)
    80000796:	a001                	j	80000796 <panic+0x38>

0000000080000798 <printfinit>:
    ;
}

void
printfinit(void)
{
    80000798:	1101                	add	sp,sp,-32
    8000079a:	ec06                	sd	ra,24(sp)
    8000079c:	e822                	sd	s0,16(sp)
    8000079e:	e426                	sd	s1,8(sp)
    800007a0:	1000                	add	s0,sp,32
  initlock(&pr.lock, "pr");
    800007a2:	0000f497          	auipc	s1,0xf
    800007a6:	25648493          	add	s1,s1,598 # 8000f9f8 <pr>
    800007aa:	00007597          	auipc	a1,0x7
    800007ae:	88658593          	add	a1,a1,-1914 # 80007030 <etext+0x30>
    800007b2:	8526                	mv	a0,s1
    800007b4:	36c000ef          	jal	80000b20 <initlock>
  pr.locking = 1;
    800007b8:	4785                	li	a5,1
    800007ba:	cc9c                	sw	a5,24(s1)
}
    800007bc:	60e2                	ld	ra,24(sp)
    800007be:	6442                	ld	s0,16(sp)
    800007c0:	64a2                	ld	s1,8(sp)
    800007c2:	6105                	add	sp,sp,32
    800007c4:	8082                	ret

00000000800007c6 <uartinit>:

void uartstart();

void
uartinit(void)
{
    800007c6:	1141                	add	sp,sp,-16
    800007c8:	e406                	sd	ra,8(sp)
    800007ca:	e022                	sd	s0,0(sp)
    800007cc:	0800                	add	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800007ce:	100007b7          	lui	a5,0x10000
    800007d2:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800007d6:	f8000713          	li	a4,-128
    800007da:	00e781a3          	sb	a4,3(a5)

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800007de:	470d                	li	a4,3
    800007e0:	00e78023          	sb	a4,0(a5)

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800007e4:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800007e8:	00e781a3          	sb	a4,3(a5)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800007ec:	469d                	li	a3,7
    800007ee:	00d78123          	sb	a3,2(a5)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800007f2:	00e780a3          	sb	a4,1(a5)

  initlock(&uart_tx_lock, "uart");
    800007f6:	00007597          	auipc	a1,0x7
    800007fa:	85a58593          	add	a1,a1,-1958 # 80007050 <digits+0x18>
    800007fe:	0000f517          	auipc	a0,0xf
    80000802:	21a50513          	add	a0,a0,538 # 8000fa18 <uart_tx_lock>
    80000806:	31a000ef          	jal	80000b20 <initlock>
}
    8000080a:	60a2                	ld	ra,8(sp)
    8000080c:	6402                	ld	s0,0(sp)
    8000080e:	0141                	add	sp,sp,16
    80000810:	8082                	ret

0000000080000812 <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000812:	1101                	add	sp,sp,-32
    80000814:	ec06                	sd	ra,24(sp)
    80000816:	e822                	sd	s0,16(sp)
    80000818:	e426                	sd	s1,8(sp)
    8000081a:	1000                	add	s0,sp,32
    8000081c:	84aa                	mv	s1,a0
  push_off();
    8000081e:	342000ef          	jal	80000b60 <push_off>

  if(panicked){
    80000822:	00007797          	auipc	a5,0x7
    80000826:	0ee7a783          	lw	a5,238(a5) # 80007910 <panicked>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000082a:	10000737          	lui	a4,0x10000
  if(panicked){
    8000082e:	c391                	beqz	a5,80000832 <uartputc_sync+0x20>
    for(;;)
    80000830:	a001                	j	80000830 <uartputc_sync+0x1e>
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80000832:	00574783          	lbu	a5,5(a4) # 10000005 <_entry-0x6ffffffb>
    80000836:	0207f793          	and	a5,a5,32
    8000083a:	dfe5                	beqz	a5,80000832 <uartputc_sync+0x20>
    ;
  WriteReg(THR, c);
    8000083c:	0ff4f513          	zext.b	a0,s1
    80000840:	100007b7          	lui	a5,0x10000
    80000844:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  pop_off();
    80000848:	39c000ef          	jal	80000be4 <pop_off>
}
    8000084c:	60e2                	ld	ra,24(sp)
    8000084e:	6442                	ld	s0,16(sp)
    80000850:	64a2                	ld	s1,8(sp)
    80000852:	6105                	add	sp,sp,32
    80000854:	8082                	ret

0000000080000856 <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    80000856:	00007797          	auipc	a5,0x7
    8000085a:	0c27b783          	ld	a5,194(a5) # 80007918 <uart_tx_r>
    8000085e:	00007717          	auipc	a4,0x7
    80000862:	0c273703          	ld	a4,194(a4) # 80007920 <uart_tx_w>
    80000866:	06f70c63          	beq	a4,a5,800008de <uartstart+0x88>
{
    8000086a:	7139                	add	sp,sp,-64
    8000086c:	fc06                	sd	ra,56(sp)
    8000086e:	f822                	sd	s0,48(sp)
    80000870:	f426                	sd	s1,40(sp)
    80000872:	f04a                	sd	s2,32(sp)
    80000874:	ec4e                	sd	s3,24(sp)
    80000876:	e852                	sd	s4,16(sp)
    80000878:	e456                	sd	s5,8(sp)
    8000087a:	0080                	add	s0,sp,64
      // transmit buffer is empty.
      ReadReg(ISR);
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    8000087c:	10000937          	lui	s2,0x10000
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    80000880:	0000fa17          	auipc	s4,0xf
    80000884:	198a0a13          	add	s4,s4,408 # 8000fa18 <uart_tx_lock>
    uart_tx_r += 1;
    80000888:	00007497          	auipc	s1,0x7
    8000088c:	09048493          	add	s1,s1,144 # 80007918 <uart_tx_r>
    if(uart_tx_w == uart_tx_r){
    80000890:	00007997          	auipc	s3,0x7
    80000894:	09098993          	add	s3,s3,144 # 80007920 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    80000898:	00594703          	lbu	a4,5(s2) # 10000005 <_entry-0x6ffffffb>
    8000089c:	02077713          	and	a4,a4,32
    800008a0:	c715                	beqz	a4,800008cc <uartstart+0x76>
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008a2:	01f7f713          	and	a4,a5,31
    800008a6:	9752                	add	a4,a4,s4
    800008a8:	01874a83          	lbu	s5,24(a4)
    uart_tx_r += 1;
    800008ac:	0785                	add	a5,a5,1
    800008ae:	e09c                	sd	a5,0(s1)
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    800008b0:	8526                	mv	a0,s1
    800008b2:	596010ef          	jal	80001e48 <wakeup>
    
    WriteReg(THR, c);
    800008b6:	01590023          	sb	s5,0(s2)
    if(uart_tx_w == uart_tx_r){
    800008ba:	609c                	ld	a5,0(s1)
    800008bc:	0009b703          	ld	a4,0(s3)
    800008c0:	fcf71ce3          	bne	a4,a5,80000898 <uartstart+0x42>
      ReadReg(ISR);
    800008c4:	100007b7          	lui	a5,0x10000
    800008c8:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>
  }
}
    800008cc:	70e2                	ld	ra,56(sp)
    800008ce:	7442                	ld	s0,48(sp)
    800008d0:	74a2                	ld	s1,40(sp)
    800008d2:	7902                	ld	s2,32(sp)
    800008d4:	69e2                	ld	s3,24(sp)
    800008d6:	6a42                	ld	s4,16(sp)
    800008d8:	6aa2                	ld	s5,8(sp)
    800008da:	6121                	add	sp,sp,64
    800008dc:	8082                	ret
      ReadReg(ISR);
    800008de:	100007b7          	lui	a5,0x10000
    800008e2:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>
      return;
    800008e6:	8082                	ret

00000000800008e8 <uartputc>:
{
    800008e8:	7179                	add	sp,sp,-48
    800008ea:	f406                	sd	ra,40(sp)
    800008ec:	f022                	sd	s0,32(sp)
    800008ee:	ec26                	sd	s1,24(sp)
    800008f0:	e84a                	sd	s2,16(sp)
    800008f2:	e44e                	sd	s3,8(sp)
    800008f4:	e052                	sd	s4,0(sp)
    800008f6:	1800                	add	s0,sp,48
    800008f8:	8a2a                	mv	s4,a0
  acquire(&uart_tx_lock);
    800008fa:	0000f517          	auipc	a0,0xf
    800008fe:	11e50513          	add	a0,a0,286 # 8000fa18 <uart_tx_lock>
    80000902:	29e000ef          	jal	80000ba0 <acquire>
  if(panicked){
    80000906:	00007797          	auipc	a5,0x7
    8000090a:	00a7a783          	lw	a5,10(a5) # 80007910 <panicked>
    8000090e:	efbd                	bnez	a5,8000098c <uartputc+0xa4>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000910:	00007717          	auipc	a4,0x7
    80000914:	01073703          	ld	a4,16(a4) # 80007920 <uart_tx_w>
    80000918:	00007797          	auipc	a5,0x7
    8000091c:	0007b783          	ld	a5,0(a5) # 80007918 <uart_tx_r>
    80000920:	02078793          	add	a5,a5,32
    sleep(&uart_tx_r, &uart_tx_lock);
    80000924:	0000f997          	auipc	s3,0xf
    80000928:	0f498993          	add	s3,s3,244 # 8000fa18 <uart_tx_lock>
    8000092c:	00007497          	auipc	s1,0x7
    80000930:	fec48493          	add	s1,s1,-20 # 80007918 <uart_tx_r>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000934:	00007917          	auipc	s2,0x7
    80000938:	fec90913          	add	s2,s2,-20 # 80007920 <uart_tx_w>
    8000093c:	00e79d63          	bne	a5,a4,80000956 <uartputc+0x6e>
    sleep(&uart_tx_r, &uart_tx_lock);
    80000940:	85ce                	mv	a1,s3
    80000942:	8526                	mv	a0,s1
    80000944:	4b8010ef          	jal	80001dfc <sleep>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000948:	00093703          	ld	a4,0(s2)
    8000094c:	609c                	ld	a5,0(s1)
    8000094e:	02078793          	add	a5,a5,32
    80000952:	fee787e3          	beq	a5,a4,80000940 <uartputc+0x58>
  uart_tx_buf[uart_tx_w % UART_TX_BUF_SIZE] = c;
    80000956:	0000f497          	auipc	s1,0xf
    8000095a:	0c248493          	add	s1,s1,194 # 8000fa18 <uart_tx_lock>
    8000095e:	01f77793          	and	a5,a4,31
    80000962:	97a6                	add	a5,a5,s1
    80000964:	01478c23          	sb	s4,24(a5)
  uart_tx_w += 1;
    80000968:	0705                	add	a4,a4,1
    8000096a:	00007797          	auipc	a5,0x7
    8000096e:	fae7bb23          	sd	a4,-74(a5) # 80007920 <uart_tx_w>
  uartstart();
    80000972:	ee5ff0ef          	jal	80000856 <uartstart>
  release(&uart_tx_lock);
    80000976:	8526                	mv	a0,s1
    80000978:	2c0000ef          	jal	80000c38 <release>
}
    8000097c:	70a2                	ld	ra,40(sp)
    8000097e:	7402                	ld	s0,32(sp)
    80000980:	64e2                	ld	s1,24(sp)
    80000982:	6942                	ld	s2,16(sp)
    80000984:	69a2                	ld	s3,8(sp)
    80000986:	6a02                	ld	s4,0(sp)
    80000988:	6145                	add	sp,sp,48
    8000098a:	8082                	ret
    for(;;)
    8000098c:	a001                	j	8000098c <uartputc+0xa4>

000000008000098e <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    8000098e:	1141                	add	sp,sp,-16
    80000990:	e422                	sd	s0,8(sp)
    80000992:	0800                	add	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    80000994:	100007b7          	lui	a5,0x10000
    80000998:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    8000099c:	8b85                	and	a5,a5,1
    8000099e:	cb81                	beqz	a5,800009ae <uartgetc+0x20>
    // input data is ready.
    return ReadReg(RHR);
    800009a0:	100007b7          	lui	a5,0x10000
    800009a4:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009a8:	6422                	ld	s0,8(sp)
    800009aa:	0141                	add	sp,sp,16
    800009ac:	8082                	ret
    return -1;
    800009ae:	557d                	li	a0,-1
    800009b0:	bfe5                	j	800009a8 <uartgetc+0x1a>

00000000800009b2 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009b2:	1101                	add	sp,sp,-32
    800009b4:	ec06                	sd	ra,24(sp)
    800009b6:	e822                	sd	s0,16(sp)
    800009b8:	e426                	sd	s1,8(sp)
    800009ba:	1000                	add	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009bc:	54fd                	li	s1,-1
    800009be:	a019                	j	800009c4 <uartintr+0x12>
      break;
    consoleintr(c);
    800009c0:	897ff0ef          	jal	80000256 <consoleintr>
    int c = uartgetc();
    800009c4:	fcbff0ef          	jal	8000098e <uartgetc>
    if(c == -1)
    800009c8:	fe951ce3          	bne	a0,s1,800009c0 <uartintr+0xe>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    800009cc:	0000f497          	auipc	s1,0xf
    800009d0:	04c48493          	add	s1,s1,76 # 8000fa18 <uart_tx_lock>
    800009d4:	8526                	mv	a0,s1
    800009d6:	1ca000ef          	jal	80000ba0 <acquire>
  uartstart();
    800009da:	e7dff0ef          	jal	80000856 <uartstart>
  release(&uart_tx_lock);
    800009de:	8526                	mv	a0,s1
    800009e0:	258000ef          	jal	80000c38 <release>
}
    800009e4:	60e2                	ld	ra,24(sp)
    800009e6:	6442                	ld	s0,16(sp)
    800009e8:	64a2                	ld	s1,8(sp)
    800009ea:	6105                	add	sp,sp,32
    800009ec:	8082                	ret

00000000800009ee <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    800009ee:	1101                	add	sp,sp,-32
    800009f0:	ec06                	sd	ra,24(sp)
    800009f2:	e822                	sd	s0,16(sp)
    800009f4:	e426                	sd	s1,8(sp)
    800009f6:	e04a                	sd	s2,0(sp)
    800009f8:	1000                	add	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    800009fa:	03451793          	sll	a5,a0,0x34
    800009fe:	e7a9                	bnez	a5,80000a48 <kfree+0x5a>
    80000a00:	84aa                	mv	s1,a0
    80000a02:	00020797          	auipc	a5,0x20
    80000a06:	27e78793          	add	a5,a5,638 # 80020c80 <end>
    80000a0a:	02f56f63          	bltu	a0,a5,80000a48 <kfree+0x5a>
    80000a0e:	47c5                	li	a5,17
    80000a10:	07ee                	sll	a5,a5,0x1b
    80000a12:	02f57b63          	bgeu	a0,a5,80000a48 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a16:	6605                	lui	a2,0x1
    80000a18:	4585                	li	a1,1
    80000a1a:	25a000ef          	jal	80000c74 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a1e:	0000f917          	auipc	s2,0xf
    80000a22:	03290913          	add	s2,s2,50 # 8000fa50 <kmem>
    80000a26:	854a                	mv	a0,s2
    80000a28:	178000ef          	jal	80000ba0 <acquire>
  r->next = kmem.freelist;
    80000a2c:	01893783          	ld	a5,24(s2)
    80000a30:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a32:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a36:	854a                	mv	a0,s2
    80000a38:	200000ef          	jal	80000c38 <release>
}
    80000a3c:	60e2                	ld	ra,24(sp)
    80000a3e:	6442                	ld	s0,16(sp)
    80000a40:	64a2                	ld	s1,8(sp)
    80000a42:	6902                	ld	s2,0(sp)
    80000a44:	6105                	add	sp,sp,32
    80000a46:	8082                	ret
    panic("kfree");
    80000a48:	00006517          	auipc	a0,0x6
    80000a4c:	61050513          	add	a0,a0,1552 # 80007058 <digits+0x20>
    80000a50:	d0fff0ef          	jal	8000075e <panic>

0000000080000a54 <freerange>:
{
    80000a54:	7179                	add	sp,sp,-48
    80000a56:	f406                	sd	ra,40(sp)
    80000a58:	f022                	sd	s0,32(sp)
    80000a5a:	ec26                	sd	s1,24(sp)
    80000a5c:	e84a                	sd	s2,16(sp)
    80000a5e:	e44e                	sd	s3,8(sp)
    80000a60:	e052                	sd	s4,0(sp)
    80000a62:	1800                	add	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000a64:	6785                	lui	a5,0x1
    80000a66:	fff78713          	add	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a6a:	00e504b3          	add	s1,a0,a4
    80000a6e:	777d                	lui	a4,0xfffff
    80000a70:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a72:	94be                	add	s1,s1,a5
    80000a74:	0095ec63          	bltu	a1,s1,80000a8c <freerange+0x38>
    80000a78:	892e                	mv	s2,a1
    kfree(p);
    80000a7a:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a7c:	6985                	lui	s3,0x1
    kfree(p);
    80000a7e:	01448533          	add	a0,s1,s4
    80000a82:	f6dff0ef          	jal	800009ee <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a86:	94ce                	add	s1,s1,s3
    80000a88:	fe997be3          	bgeu	s2,s1,80000a7e <freerange+0x2a>
}
    80000a8c:	70a2                	ld	ra,40(sp)
    80000a8e:	7402                	ld	s0,32(sp)
    80000a90:	64e2                	ld	s1,24(sp)
    80000a92:	6942                	ld	s2,16(sp)
    80000a94:	69a2                	ld	s3,8(sp)
    80000a96:	6a02                	ld	s4,0(sp)
    80000a98:	6145                	add	sp,sp,48
    80000a9a:	8082                	ret

0000000080000a9c <kinit>:
{
    80000a9c:	1141                	add	sp,sp,-16
    80000a9e:	e406                	sd	ra,8(sp)
    80000aa0:	e022                	sd	s0,0(sp)
    80000aa2:	0800                	add	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000aa4:	00006597          	auipc	a1,0x6
    80000aa8:	5bc58593          	add	a1,a1,1468 # 80007060 <digits+0x28>
    80000aac:	0000f517          	auipc	a0,0xf
    80000ab0:	fa450513          	add	a0,a0,-92 # 8000fa50 <kmem>
    80000ab4:	06c000ef          	jal	80000b20 <initlock>
  freerange(end, (void*)PHYSTOP);
    80000ab8:	45c5                	li	a1,17
    80000aba:	05ee                	sll	a1,a1,0x1b
    80000abc:	00020517          	auipc	a0,0x20
    80000ac0:	1c450513          	add	a0,a0,452 # 80020c80 <end>
    80000ac4:	f91ff0ef          	jal	80000a54 <freerange>
}
    80000ac8:	60a2                	ld	ra,8(sp)
    80000aca:	6402                	ld	s0,0(sp)
    80000acc:	0141                	add	sp,sp,16
    80000ace:	8082                	ret

0000000080000ad0 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000ad0:	1101                	add	sp,sp,-32
    80000ad2:	ec06                	sd	ra,24(sp)
    80000ad4:	e822                	sd	s0,16(sp)
    80000ad6:	e426                	sd	s1,8(sp)
    80000ad8:	1000                	add	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000ada:	0000f497          	auipc	s1,0xf
    80000ade:	f7648493          	add	s1,s1,-138 # 8000fa50 <kmem>
    80000ae2:	8526                	mv	a0,s1
    80000ae4:	0bc000ef          	jal	80000ba0 <acquire>
  r = kmem.freelist;
    80000ae8:	6c84                	ld	s1,24(s1)
  if(r)
    80000aea:	c485                	beqz	s1,80000b12 <kalloc+0x42>
    kmem.freelist = r->next;
    80000aec:	609c                	ld	a5,0(s1)
    80000aee:	0000f517          	auipc	a0,0xf
    80000af2:	f6250513          	add	a0,a0,-158 # 8000fa50 <kmem>
    80000af6:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000af8:	140000ef          	jal	80000c38 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000afc:	6605                	lui	a2,0x1
    80000afe:	4595                	li	a1,5
    80000b00:	8526                	mv	a0,s1
    80000b02:	172000ef          	jal	80000c74 <memset>
  return (void*)r;
}
    80000b06:	8526                	mv	a0,s1
    80000b08:	60e2                	ld	ra,24(sp)
    80000b0a:	6442                	ld	s0,16(sp)
    80000b0c:	64a2                	ld	s1,8(sp)
    80000b0e:	6105                	add	sp,sp,32
    80000b10:	8082                	ret
  release(&kmem.lock);
    80000b12:	0000f517          	auipc	a0,0xf
    80000b16:	f3e50513          	add	a0,a0,-194 # 8000fa50 <kmem>
    80000b1a:	11e000ef          	jal	80000c38 <release>
  if(r)
    80000b1e:	b7e5                	j	80000b06 <kalloc+0x36>

0000000080000b20 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b20:	1141                	add	sp,sp,-16
    80000b22:	e422                	sd	s0,8(sp)
    80000b24:	0800                	add	s0,sp,16
  lk->name = name;
    80000b26:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b28:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b2c:	00053823          	sd	zero,16(a0)
}
    80000b30:	6422                	ld	s0,8(sp)
    80000b32:	0141                	add	sp,sp,16
    80000b34:	8082                	ret

0000000080000b36 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b36:	411c                	lw	a5,0(a0)
    80000b38:	e399                	bnez	a5,80000b3e <holding+0x8>
    80000b3a:	4501                	li	a0,0
  return r;
}
    80000b3c:	8082                	ret
{
    80000b3e:	1101                	add	sp,sp,-32
    80000b40:	ec06                	sd	ra,24(sp)
    80000b42:	e822                	sd	s0,16(sp)
    80000b44:	e426                	sd	s1,8(sp)
    80000b46:	1000                	add	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000b48:	6904                	ld	s1,16(a0)
    80000b4a:	4cb000ef          	jal	80001814 <mycpu>
    80000b4e:	40a48533          	sub	a0,s1,a0
    80000b52:	00153513          	seqz	a0,a0
}
    80000b56:	60e2                	ld	ra,24(sp)
    80000b58:	6442                	ld	s0,16(sp)
    80000b5a:	64a2                	ld	s1,8(sp)
    80000b5c:	6105                	add	sp,sp,32
    80000b5e:	8082                	ret

0000000080000b60 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000b60:	1101                	add	sp,sp,-32
    80000b62:	ec06                	sd	ra,24(sp)
    80000b64:	e822                	sd	s0,16(sp)
    80000b66:	e426                	sd	s1,8(sp)
    80000b68:	1000                	add	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000b6a:	100024f3          	csrr	s1,sstatus
    80000b6e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000b72:	9bf5                	and	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000b74:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000b78:	49d000ef          	jal	80001814 <mycpu>
    80000b7c:	5d3c                	lw	a5,120(a0)
    80000b7e:	cb99                	beqz	a5,80000b94 <push_off+0x34>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000b80:	495000ef          	jal	80001814 <mycpu>
    80000b84:	5d3c                	lw	a5,120(a0)
    80000b86:	2785                	addw	a5,a5,1
    80000b88:	dd3c                	sw	a5,120(a0)
}
    80000b8a:	60e2                	ld	ra,24(sp)
    80000b8c:	6442                	ld	s0,16(sp)
    80000b8e:	64a2                	ld	s1,8(sp)
    80000b90:	6105                	add	sp,sp,32
    80000b92:	8082                	ret
    mycpu()->intena = old;
    80000b94:	481000ef          	jal	80001814 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000b98:	8085                	srl	s1,s1,0x1
    80000b9a:	8885                	and	s1,s1,1
    80000b9c:	dd64                	sw	s1,124(a0)
    80000b9e:	b7cd                	j	80000b80 <push_off+0x20>

0000000080000ba0 <acquire>:
{
    80000ba0:	1101                	add	sp,sp,-32
    80000ba2:	ec06                	sd	ra,24(sp)
    80000ba4:	e822                	sd	s0,16(sp)
    80000ba6:	e426                	sd	s1,8(sp)
    80000ba8:	1000                	add	s0,sp,32
    80000baa:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000bac:	fb5ff0ef          	jal	80000b60 <push_off>
  if(holding(lk))
    80000bb0:	8526                	mv	a0,s1
    80000bb2:	f85ff0ef          	jal	80000b36 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000bb6:	4705                	li	a4,1
  if(holding(lk))
    80000bb8:	e105                	bnez	a0,80000bd8 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000bba:	87ba                	mv	a5,a4
    80000bbc:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000bc0:	2781                	sext.w	a5,a5
    80000bc2:	ffe5                	bnez	a5,80000bba <acquire+0x1a>
  __sync_synchronize();
    80000bc4:	0ff0000f          	fence
  lk->cpu = mycpu();
    80000bc8:	44d000ef          	jal	80001814 <mycpu>
    80000bcc:	e888                	sd	a0,16(s1)
}
    80000bce:	60e2                	ld	ra,24(sp)
    80000bd0:	6442                	ld	s0,16(sp)
    80000bd2:	64a2                	ld	s1,8(sp)
    80000bd4:	6105                	add	sp,sp,32
    80000bd6:	8082                	ret
    panic("acquire");
    80000bd8:	00006517          	auipc	a0,0x6
    80000bdc:	49050513          	add	a0,a0,1168 # 80007068 <digits+0x30>
    80000be0:	b7fff0ef          	jal	8000075e <panic>

0000000080000be4 <pop_off>:

void
pop_off(void)
{
    80000be4:	1141                	add	sp,sp,-16
    80000be6:	e406                	sd	ra,8(sp)
    80000be8:	e022                	sd	s0,0(sp)
    80000bea:	0800                	add	s0,sp,16
  struct cpu *c = mycpu();
    80000bec:	429000ef          	jal	80001814 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000bf0:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000bf4:	8b89                	and	a5,a5,2
  if(intr_get())
    80000bf6:	e78d                	bnez	a5,80000c20 <pop_off+0x3c>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000bf8:	5d3c                	lw	a5,120(a0)
    80000bfa:	02f05963          	blez	a5,80000c2c <pop_off+0x48>
    panic("pop_off");
  c->noff -= 1;
    80000bfe:	37fd                	addw	a5,a5,-1
    80000c00:	0007871b          	sext.w	a4,a5
    80000c04:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c06:	eb09                	bnez	a4,80000c18 <pop_off+0x34>
    80000c08:	5d7c                	lw	a5,124(a0)
    80000c0a:	c799                	beqz	a5,80000c18 <pop_off+0x34>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c0c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c10:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c14:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000c18:	60a2                	ld	ra,8(sp)
    80000c1a:	6402                	ld	s0,0(sp)
    80000c1c:	0141                	add	sp,sp,16
    80000c1e:	8082                	ret
    panic("pop_off - interruptible");
    80000c20:	00006517          	auipc	a0,0x6
    80000c24:	45050513          	add	a0,a0,1104 # 80007070 <digits+0x38>
    80000c28:	b37ff0ef          	jal	8000075e <panic>
    panic("pop_off");
    80000c2c:	00006517          	auipc	a0,0x6
    80000c30:	45c50513          	add	a0,a0,1116 # 80007088 <digits+0x50>
    80000c34:	b2bff0ef          	jal	8000075e <panic>

0000000080000c38 <release>:
{
    80000c38:	1101                	add	sp,sp,-32
    80000c3a:	ec06                	sd	ra,24(sp)
    80000c3c:	e822                	sd	s0,16(sp)
    80000c3e:	e426                	sd	s1,8(sp)
    80000c40:	1000                	add	s0,sp,32
    80000c42:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000c44:	ef3ff0ef          	jal	80000b36 <holding>
    80000c48:	c105                	beqz	a0,80000c68 <release+0x30>
  lk->cpu = 0;
    80000c4a:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000c4e:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    80000c52:	0f50000f          	fence	iorw,ow
    80000c56:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    80000c5a:	f8bff0ef          	jal	80000be4 <pop_off>
}
    80000c5e:	60e2                	ld	ra,24(sp)
    80000c60:	6442                	ld	s0,16(sp)
    80000c62:	64a2                	ld	s1,8(sp)
    80000c64:	6105                	add	sp,sp,32
    80000c66:	8082                	ret
    panic("release");
    80000c68:	00006517          	auipc	a0,0x6
    80000c6c:	42850513          	add	a0,a0,1064 # 80007090 <digits+0x58>
    80000c70:	aefff0ef          	jal	8000075e <panic>

0000000080000c74 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000c74:	1141                	add	sp,sp,-16
    80000c76:	e422                	sd	s0,8(sp)
    80000c78:	0800                	add	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000c7a:	ca19                	beqz	a2,80000c90 <memset+0x1c>
    80000c7c:	87aa                	mv	a5,a0
    80000c7e:	1602                	sll	a2,a2,0x20
    80000c80:	9201                	srl	a2,a2,0x20
    80000c82:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000c86:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000c8a:	0785                	add	a5,a5,1
    80000c8c:	fee79de3          	bne	a5,a4,80000c86 <memset+0x12>
  }
  return dst;
}
    80000c90:	6422                	ld	s0,8(sp)
    80000c92:	0141                	add	sp,sp,16
    80000c94:	8082                	ret

0000000080000c96 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000c96:	1141                	add	sp,sp,-16
    80000c98:	e422                	sd	s0,8(sp)
    80000c9a:	0800                	add	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000c9c:	ca05                	beqz	a2,80000ccc <memcmp+0x36>
    80000c9e:	fff6069b          	addw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000ca2:	1682                	sll	a3,a3,0x20
    80000ca4:	9281                	srl	a3,a3,0x20
    80000ca6:	0685                	add	a3,a3,1
    80000ca8:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000caa:	00054783          	lbu	a5,0(a0)
    80000cae:	0005c703          	lbu	a4,0(a1)
    80000cb2:	00e79863          	bne	a5,a4,80000cc2 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000cb6:	0505                	add	a0,a0,1
    80000cb8:	0585                	add	a1,a1,1
  while(n-- > 0){
    80000cba:	fed518e3          	bne	a0,a3,80000caa <memcmp+0x14>
  }

  return 0;
    80000cbe:	4501                	li	a0,0
    80000cc0:	a019                	j	80000cc6 <memcmp+0x30>
      return *s1 - *s2;
    80000cc2:	40e7853b          	subw	a0,a5,a4
}
    80000cc6:	6422                	ld	s0,8(sp)
    80000cc8:	0141                	add	sp,sp,16
    80000cca:	8082                	ret
  return 0;
    80000ccc:	4501                	li	a0,0
    80000cce:	bfe5                	j	80000cc6 <memcmp+0x30>

0000000080000cd0 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000cd0:	1141                	add	sp,sp,-16
    80000cd2:	e422                	sd	s0,8(sp)
    80000cd4:	0800                	add	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000cd6:	c205                	beqz	a2,80000cf6 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000cd8:	02a5e263          	bltu	a1,a0,80000cfc <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000cdc:	1602                	sll	a2,a2,0x20
    80000cde:	9201                	srl	a2,a2,0x20
    80000ce0:	00c587b3          	add	a5,a1,a2
{
    80000ce4:	872a                	mv	a4,a0
      *d++ = *s++;
    80000ce6:	0585                	add	a1,a1,1
    80000ce8:	0705                	add	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffde381>
    80000cea:	fff5c683          	lbu	a3,-1(a1)
    80000cee:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000cf2:	fef59ae3          	bne	a1,a5,80000ce6 <memmove+0x16>

  return dst;
}
    80000cf6:	6422                	ld	s0,8(sp)
    80000cf8:	0141                	add	sp,sp,16
    80000cfa:	8082                	ret
  if(s < d && s + n > d){
    80000cfc:	02061693          	sll	a3,a2,0x20
    80000d00:	9281                	srl	a3,a3,0x20
    80000d02:	00d58733          	add	a4,a1,a3
    80000d06:	fce57be3          	bgeu	a0,a4,80000cdc <memmove+0xc>
    d += n;
    80000d0a:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000d0c:	fff6079b          	addw	a5,a2,-1
    80000d10:	1782                	sll	a5,a5,0x20
    80000d12:	9381                	srl	a5,a5,0x20
    80000d14:	fff7c793          	not	a5,a5
    80000d18:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d1a:	177d                	add	a4,a4,-1
    80000d1c:	16fd                	add	a3,a3,-1
    80000d1e:	00074603          	lbu	a2,0(a4)
    80000d22:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000d26:	fee79ae3          	bne	a5,a4,80000d1a <memmove+0x4a>
    80000d2a:	b7f1                	j	80000cf6 <memmove+0x26>

0000000080000d2c <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000d2c:	1141                	add	sp,sp,-16
    80000d2e:	e406                	sd	ra,8(sp)
    80000d30:	e022                	sd	s0,0(sp)
    80000d32:	0800                	add	s0,sp,16
  return memmove(dst, src, n);
    80000d34:	f9dff0ef          	jal	80000cd0 <memmove>
}
    80000d38:	60a2                	ld	ra,8(sp)
    80000d3a:	6402                	ld	s0,0(sp)
    80000d3c:	0141                	add	sp,sp,16
    80000d3e:	8082                	ret

0000000080000d40 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000d40:	1141                	add	sp,sp,-16
    80000d42:	e422                	sd	s0,8(sp)
    80000d44:	0800                	add	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000d46:	ce11                	beqz	a2,80000d62 <strncmp+0x22>
    80000d48:	00054783          	lbu	a5,0(a0)
    80000d4c:	cf89                	beqz	a5,80000d66 <strncmp+0x26>
    80000d4e:	0005c703          	lbu	a4,0(a1)
    80000d52:	00f71a63          	bne	a4,a5,80000d66 <strncmp+0x26>
    n--, p++, q++;
    80000d56:	367d                	addw	a2,a2,-1
    80000d58:	0505                	add	a0,a0,1
    80000d5a:	0585                	add	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000d5c:	f675                	bnez	a2,80000d48 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000d5e:	4501                	li	a0,0
    80000d60:	a809                	j	80000d72 <strncmp+0x32>
    80000d62:	4501                	li	a0,0
    80000d64:	a039                	j	80000d72 <strncmp+0x32>
  if(n == 0)
    80000d66:	ca09                	beqz	a2,80000d78 <strncmp+0x38>
  return (uchar)*p - (uchar)*q;
    80000d68:	00054503          	lbu	a0,0(a0)
    80000d6c:	0005c783          	lbu	a5,0(a1)
    80000d70:	9d1d                	subw	a0,a0,a5
}
    80000d72:	6422                	ld	s0,8(sp)
    80000d74:	0141                	add	sp,sp,16
    80000d76:	8082                	ret
    return 0;
    80000d78:	4501                	li	a0,0
    80000d7a:	bfe5                	j	80000d72 <strncmp+0x32>

0000000080000d7c <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000d7c:	1141                	add	sp,sp,-16
    80000d7e:	e422                	sd	s0,8(sp)
    80000d80:	0800                	add	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000d82:	87aa                	mv	a5,a0
    80000d84:	86b2                	mv	a3,a2
    80000d86:	367d                	addw	a2,a2,-1
    80000d88:	00d05963          	blez	a3,80000d9a <strncpy+0x1e>
    80000d8c:	0785                	add	a5,a5,1
    80000d8e:	0005c703          	lbu	a4,0(a1)
    80000d92:	fee78fa3          	sb	a4,-1(a5)
    80000d96:	0585                	add	a1,a1,1
    80000d98:	f775                	bnez	a4,80000d84 <strncpy+0x8>
    ;
  while(n-- > 0)
    80000d9a:	873e                	mv	a4,a5
    80000d9c:	9fb5                	addw	a5,a5,a3
    80000d9e:	37fd                	addw	a5,a5,-1
    80000da0:	00c05963          	blez	a2,80000db2 <strncpy+0x36>
    *s++ = 0;
    80000da4:	0705                	add	a4,a4,1
    80000da6:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000daa:	40e786bb          	subw	a3,a5,a4
    80000dae:	fed04be3          	bgtz	a3,80000da4 <strncpy+0x28>
  return os;
}
    80000db2:	6422                	ld	s0,8(sp)
    80000db4:	0141                	add	sp,sp,16
    80000db6:	8082                	ret

0000000080000db8 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000db8:	1141                	add	sp,sp,-16
    80000dba:	e422                	sd	s0,8(sp)
    80000dbc:	0800                	add	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000dbe:	02c05363          	blez	a2,80000de4 <safestrcpy+0x2c>
    80000dc2:	fff6069b          	addw	a3,a2,-1
    80000dc6:	1682                	sll	a3,a3,0x20
    80000dc8:	9281                	srl	a3,a3,0x20
    80000dca:	96ae                	add	a3,a3,a1
    80000dcc:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000dce:	00d58963          	beq	a1,a3,80000de0 <safestrcpy+0x28>
    80000dd2:	0585                	add	a1,a1,1
    80000dd4:	0785                	add	a5,a5,1
    80000dd6:	fff5c703          	lbu	a4,-1(a1)
    80000dda:	fee78fa3          	sb	a4,-1(a5)
    80000dde:	fb65                	bnez	a4,80000dce <safestrcpy+0x16>
    ;
  *s = 0;
    80000de0:	00078023          	sb	zero,0(a5)
  return os;
}
    80000de4:	6422                	ld	s0,8(sp)
    80000de6:	0141                	add	sp,sp,16
    80000de8:	8082                	ret

0000000080000dea <strlen>:

int
strlen(const char *s)
{
    80000dea:	1141                	add	sp,sp,-16
    80000dec:	e422                	sd	s0,8(sp)
    80000dee:	0800                	add	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000df0:	00054783          	lbu	a5,0(a0)
    80000df4:	cf91                	beqz	a5,80000e10 <strlen+0x26>
    80000df6:	0505                	add	a0,a0,1
    80000df8:	87aa                	mv	a5,a0
    80000dfa:	86be                	mv	a3,a5
    80000dfc:	0785                	add	a5,a5,1
    80000dfe:	fff7c703          	lbu	a4,-1(a5)
    80000e02:	ff65                	bnez	a4,80000dfa <strlen+0x10>
    80000e04:	40a6853b          	subw	a0,a3,a0
    80000e08:	2505                	addw	a0,a0,1
    ;
  return n;
}
    80000e0a:	6422                	ld	s0,8(sp)
    80000e0c:	0141                	add	sp,sp,16
    80000e0e:	8082                	ret
  for(n = 0; s[n]; n++)
    80000e10:	4501                	li	a0,0
    80000e12:	bfe5                	j	80000e0a <strlen+0x20>

0000000080000e14 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e14:	1141                	add	sp,sp,-16
    80000e16:	e406                	sd	ra,8(sp)
    80000e18:	e022                	sd	s0,0(sp)
    80000e1a:	0800                	add	s0,sp,16
  if(cpuid() == 0){
    80000e1c:	1e9000ef          	jal	80001804 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000e20:	00007717          	auipc	a4,0x7
    80000e24:	b0870713          	add	a4,a4,-1272 # 80007928 <started>
  if(cpuid() == 0){
    80000e28:	c51d                	beqz	a0,80000e56 <main+0x42>
    while(started == 0)
    80000e2a:	431c                	lw	a5,0(a4)
    80000e2c:	2781                	sext.w	a5,a5
    80000e2e:	dff5                	beqz	a5,80000e2a <main+0x16>
      ;
    __sync_synchronize();
    80000e30:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    80000e34:	1d1000ef          	jal	80001804 <cpuid>
    80000e38:	85aa                	mv	a1,a0
    80000e3a:	00006517          	auipc	a0,0x6
    80000e3e:	27650513          	add	a0,a0,630 # 800070b0 <digits+0x78>
    80000e42:	e5cff0ef          	jal	8000049e <printf>
    kvminithart();    // turn on paging
    80000e46:	080000ef          	jal	80000ec6 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000e4a:	4d4010ef          	jal	8000231e <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000e4e:	2b6040ef          	jal	80005104 <plicinithart>
  }

  scheduler();        
    80000e52:	611000ef          	jal	80001c62 <scheduler>
    consoleinit();
    80000e56:	d72ff0ef          	jal	800003c8 <consoleinit>
    printfinit();
    80000e5a:	93fff0ef          	jal	80000798 <printfinit>
    printf("\n");
    80000e5e:	00006517          	auipc	a0,0x6
    80000e62:	26250513          	add	a0,a0,610 # 800070c0 <digits+0x88>
    80000e66:	e38ff0ef          	jal	8000049e <printf>
    printf("xv6 kernel is booting\n");
    80000e6a:	00006517          	auipc	a0,0x6
    80000e6e:	22e50513          	add	a0,a0,558 # 80007098 <digits+0x60>
    80000e72:	e2cff0ef          	jal	8000049e <printf>
    printf("\n");
    80000e76:	00006517          	auipc	a0,0x6
    80000e7a:	24a50513          	add	a0,a0,586 # 800070c0 <digits+0x88>
    80000e7e:	e20ff0ef          	jal	8000049e <printf>
    kinit();         // physical page allocator
    80000e82:	c1bff0ef          	jal	80000a9c <kinit>
    kvminit();       // create kernel page table
    80000e86:	2ca000ef          	jal	80001150 <kvminit>
    kvminithart();   // turn on paging
    80000e8a:	03c000ef          	jal	80000ec6 <kvminithart>
    procinit();      // process table
    80000e8e:	0cf000ef          	jal	8000175c <procinit>
    trapinit();      // trap vectors
    80000e92:	468010ef          	jal	800022fa <trapinit>
    trapinithart();  // install kernel trap vector
    80000e96:	488010ef          	jal	8000231e <trapinithart>
    plicinit();      // set up interrupt controller
    80000e9a:	254040ef          	jal	800050ee <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000e9e:	266040ef          	jal	80005104 <plicinithart>
    binit();         // buffer cache
    80000ea2:	341010ef          	jal	800029e2 <binit>
    iinit();         // inode table
    80000ea6:	11a020ef          	jal	80002fc0 <iinit>
    fileinit();      // file table
    80000eaa:	68d020ef          	jal	80003d36 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000eae:	346040ef          	jal	800051f4 <virtio_disk_init>
    userinit();      // first user process
    80000eb2:	3e7000ef          	jal	80001a98 <userinit>
    __sync_synchronize();
    80000eb6:	0ff0000f          	fence
    started = 1;
    80000eba:	4785                	li	a5,1
    80000ebc:	00007717          	auipc	a4,0x7
    80000ec0:	a6f72623          	sw	a5,-1428(a4) # 80007928 <started>
    80000ec4:	b779                	j	80000e52 <main+0x3e>

0000000080000ec6 <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    80000ec6:	1141                	add	sp,sp,-16
    80000ec8:	e422                	sd	s0,8(sp)
    80000eca:	0800                	add	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000ecc:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000ed0:	00007797          	auipc	a5,0x7
    80000ed4:	a607b783          	ld	a5,-1440(a5) # 80007930 <kernel_pagetable>
    80000ed8:	83b1                	srl	a5,a5,0xc
    80000eda:	577d                	li	a4,-1
    80000edc:	177e                	sll	a4,a4,0x3f
    80000ede:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000ee0:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80000ee4:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000ee8:	6422                	ld	s0,8(sp)
    80000eea:	0141                	add	sp,sp,16
    80000eec:	8082                	ret

0000000080000eee <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000eee:	7139                	add	sp,sp,-64
    80000ef0:	fc06                	sd	ra,56(sp)
    80000ef2:	f822                	sd	s0,48(sp)
    80000ef4:	f426                	sd	s1,40(sp)
    80000ef6:	f04a                	sd	s2,32(sp)
    80000ef8:	ec4e                	sd	s3,24(sp)
    80000efa:	e852                	sd	s4,16(sp)
    80000efc:	e456                	sd	s5,8(sp)
    80000efe:	e05a                	sd	s6,0(sp)
    80000f00:	0080                	add	s0,sp,64
    80000f02:	84aa                	mv	s1,a0
    80000f04:	89ae                	mv	s3,a1
    80000f06:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80000f08:	57fd                	li	a5,-1
    80000f0a:	83e9                	srl	a5,a5,0x1a
    80000f0c:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80000f0e:	4b31                	li	s6,12
  if(va >= MAXVA)
    80000f10:	02b7fc63          	bgeu	a5,a1,80000f48 <walk+0x5a>
    panic("walk");
    80000f14:	00006517          	auipc	a0,0x6
    80000f18:	1b450513          	add	a0,a0,436 # 800070c8 <digits+0x90>
    80000f1c:	843ff0ef          	jal	8000075e <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80000f20:	060a8263          	beqz	s5,80000f84 <walk+0x96>
    80000f24:	badff0ef          	jal	80000ad0 <kalloc>
    80000f28:	84aa                	mv	s1,a0
    80000f2a:	c139                	beqz	a0,80000f70 <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000f2c:	6605                	lui	a2,0x1
    80000f2e:	4581                	li	a1,0
    80000f30:	d45ff0ef          	jal	80000c74 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80000f34:	00c4d793          	srl	a5,s1,0xc
    80000f38:	07aa                	sll	a5,a5,0xa
    80000f3a:	0017e793          	or	a5,a5,1
    80000f3e:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80000f42:	3a5d                	addw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffde377>
    80000f44:	036a0063          	beq	s4,s6,80000f64 <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    80000f48:	0149d933          	srl	s2,s3,s4
    80000f4c:	1ff97913          	and	s2,s2,511
    80000f50:	090e                	sll	s2,s2,0x3
    80000f52:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80000f54:	00093483          	ld	s1,0(s2)
    80000f58:	0014f793          	and	a5,s1,1
    80000f5c:	d3f1                	beqz	a5,80000f20 <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000f5e:	80a9                	srl	s1,s1,0xa
    80000f60:	04b2                	sll	s1,s1,0xc
    80000f62:	b7c5                	j	80000f42 <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    80000f64:	00c9d513          	srl	a0,s3,0xc
    80000f68:	1ff57513          	and	a0,a0,511
    80000f6c:	050e                	sll	a0,a0,0x3
    80000f6e:	9526                	add	a0,a0,s1
}
    80000f70:	70e2                	ld	ra,56(sp)
    80000f72:	7442                	ld	s0,48(sp)
    80000f74:	74a2                	ld	s1,40(sp)
    80000f76:	7902                	ld	s2,32(sp)
    80000f78:	69e2                	ld	s3,24(sp)
    80000f7a:	6a42                	ld	s4,16(sp)
    80000f7c:	6aa2                	ld	s5,8(sp)
    80000f7e:	6b02                	ld	s6,0(sp)
    80000f80:	6121                	add	sp,sp,64
    80000f82:	8082                	ret
        return 0;
    80000f84:	4501                	li	a0,0
    80000f86:	b7ed                	j	80000f70 <walk+0x82>

0000000080000f88 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80000f88:	57fd                	li	a5,-1
    80000f8a:	83e9                	srl	a5,a5,0x1a
    80000f8c:	00b7f463          	bgeu	a5,a1,80000f94 <walkaddr+0xc>
    return 0;
    80000f90:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000f92:	8082                	ret
{
    80000f94:	1141                	add	sp,sp,-16
    80000f96:	e406                	sd	ra,8(sp)
    80000f98:	e022                	sd	s0,0(sp)
    80000f9a:	0800                	add	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000f9c:	4601                	li	a2,0
    80000f9e:	f51ff0ef          	jal	80000eee <walk>
  if(pte == 0)
    80000fa2:	c105                	beqz	a0,80000fc2 <walkaddr+0x3a>
  if((*pte & PTE_V) == 0)
    80000fa4:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80000fa6:	0117f693          	and	a3,a5,17
    80000faa:	4745                	li	a4,17
    return 0;
    80000fac:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80000fae:	00e68663          	beq	a3,a4,80000fba <walkaddr+0x32>
}
    80000fb2:	60a2                	ld	ra,8(sp)
    80000fb4:	6402                	ld	s0,0(sp)
    80000fb6:	0141                	add	sp,sp,16
    80000fb8:	8082                	ret
  pa = PTE2PA(*pte);
    80000fba:	83a9                	srl	a5,a5,0xa
    80000fbc:	00c79513          	sll	a0,a5,0xc
  return pa;
    80000fc0:	bfcd                	j	80000fb2 <walkaddr+0x2a>
    return 0;
    80000fc2:	4501                	li	a0,0
    80000fc4:	b7fd                	j	80000fb2 <walkaddr+0x2a>

0000000080000fc6 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80000fc6:	715d                	add	sp,sp,-80
    80000fc8:	e486                	sd	ra,72(sp)
    80000fca:	e0a2                	sd	s0,64(sp)
    80000fcc:	fc26                	sd	s1,56(sp)
    80000fce:	f84a                	sd	s2,48(sp)
    80000fd0:	f44e                	sd	s3,40(sp)
    80000fd2:	f052                	sd	s4,32(sp)
    80000fd4:	ec56                	sd	s5,24(sp)
    80000fd6:	e85a                	sd	s6,16(sp)
    80000fd8:	e45e                	sd	s7,8(sp)
    80000fda:	0880                	add	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80000fdc:	03459793          	sll	a5,a1,0x34
    80000fe0:	e7a9                	bnez	a5,8000102a <mappages+0x64>
    80000fe2:	8aaa                	mv	s5,a0
    80000fe4:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    80000fe6:	03461793          	sll	a5,a2,0x34
    80000fea:	e7b1                	bnez	a5,80001036 <mappages+0x70>
    panic("mappages: size not aligned");

  if(size == 0)
    80000fec:	ca39                	beqz	a2,80001042 <mappages+0x7c>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    80000fee:	77fd                	lui	a5,0xfffff
    80000ff0:	963e                	add	a2,a2,a5
    80000ff2:	00b609b3          	add	s3,a2,a1
  a = va;
    80000ff6:	892e                	mv	s2,a1
    80000ff8:	40b68a33          	sub	s4,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    80000ffc:	6b85                	lui	s7,0x1
    80000ffe:	012a04b3          	add	s1,s4,s2
    if((pte = walk(pagetable, a, 1)) == 0)
    80001002:	4605                	li	a2,1
    80001004:	85ca                	mv	a1,s2
    80001006:	8556                	mv	a0,s5
    80001008:	ee7ff0ef          	jal	80000eee <walk>
    8000100c:	c539                	beqz	a0,8000105a <mappages+0x94>
    if(*pte & PTE_V)
    8000100e:	611c                	ld	a5,0(a0)
    80001010:	8b85                	and	a5,a5,1
    80001012:	ef95                	bnez	a5,8000104e <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001014:	80b1                	srl	s1,s1,0xc
    80001016:	04aa                	sll	s1,s1,0xa
    80001018:	0164e4b3          	or	s1,s1,s6
    8000101c:	0014e493          	or	s1,s1,1
    80001020:	e104                	sd	s1,0(a0)
    if(a == last)
    80001022:	05390863          	beq	s2,s3,80001072 <mappages+0xac>
    a += PGSIZE;
    80001026:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    80001028:	bfd9                	j	80000ffe <mappages+0x38>
    panic("mappages: va not aligned");
    8000102a:	00006517          	auipc	a0,0x6
    8000102e:	0a650513          	add	a0,a0,166 # 800070d0 <digits+0x98>
    80001032:	f2cff0ef          	jal	8000075e <panic>
    panic("mappages: size not aligned");
    80001036:	00006517          	auipc	a0,0x6
    8000103a:	0ba50513          	add	a0,a0,186 # 800070f0 <digits+0xb8>
    8000103e:	f20ff0ef          	jal	8000075e <panic>
    panic("mappages: size");
    80001042:	00006517          	auipc	a0,0x6
    80001046:	0ce50513          	add	a0,a0,206 # 80007110 <digits+0xd8>
    8000104a:	f14ff0ef          	jal	8000075e <panic>
      panic("mappages: remap");
    8000104e:	00006517          	auipc	a0,0x6
    80001052:	0d250513          	add	a0,a0,210 # 80007120 <digits+0xe8>
    80001056:	f08ff0ef          	jal	8000075e <panic>
      return -1;
    8000105a:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    8000105c:	60a6                	ld	ra,72(sp)
    8000105e:	6406                	ld	s0,64(sp)
    80001060:	74e2                	ld	s1,56(sp)
    80001062:	7942                	ld	s2,48(sp)
    80001064:	79a2                	ld	s3,40(sp)
    80001066:	7a02                	ld	s4,32(sp)
    80001068:	6ae2                	ld	s5,24(sp)
    8000106a:	6b42                	ld	s6,16(sp)
    8000106c:	6ba2                	ld	s7,8(sp)
    8000106e:	6161                	add	sp,sp,80
    80001070:	8082                	ret
  return 0;
    80001072:	4501                	li	a0,0
    80001074:	b7e5                	j	8000105c <mappages+0x96>

0000000080001076 <kvmmap>:
{
    80001076:	1141                	add	sp,sp,-16
    80001078:	e406                	sd	ra,8(sp)
    8000107a:	e022                	sd	s0,0(sp)
    8000107c:	0800                	add	s0,sp,16
    8000107e:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001080:	86b2                	mv	a3,a2
    80001082:	863e                	mv	a2,a5
    80001084:	f43ff0ef          	jal	80000fc6 <mappages>
    80001088:	e509                	bnez	a0,80001092 <kvmmap+0x1c>
}
    8000108a:	60a2                	ld	ra,8(sp)
    8000108c:	6402                	ld	s0,0(sp)
    8000108e:	0141                	add	sp,sp,16
    80001090:	8082                	ret
    panic("kvmmap");
    80001092:	00006517          	auipc	a0,0x6
    80001096:	09e50513          	add	a0,a0,158 # 80007130 <digits+0xf8>
    8000109a:	ec4ff0ef          	jal	8000075e <panic>

000000008000109e <kvmmake>:
{
    8000109e:	1101                	add	sp,sp,-32
    800010a0:	ec06                	sd	ra,24(sp)
    800010a2:	e822                	sd	s0,16(sp)
    800010a4:	e426                	sd	s1,8(sp)
    800010a6:	e04a                	sd	s2,0(sp)
    800010a8:	1000                	add	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    800010aa:	a27ff0ef          	jal	80000ad0 <kalloc>
    800010ae:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800010b0:	6605                	lui	a2,0x1
    800010b2:	4581                	li	a1,0
    800010b4:	bc1ff0ef          	jal	80000c74 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800010b8:	4719                	li	a4,6
    800010ba:	6685                	lui	a3,0x1
    800010bc:	10000637          	lui	a2,0x10000
    800010c0:	100005b7          	lui	a1,0x10000
    800010c4:	8526                	mv	a0,s1
    800010c6:	fb1ff0ef          	jal	80001076 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800010ca:	4719                	li	a4,6
    800010cc:	6685                	lui	a3,0x1
    800010ce:	10001637          	lui	a2,0x10001
    800010d2:	100015b7          	lui	a1,0x10001
    800010d6:	8526                	mv	a0,s1
    800010d8:	f9fff0ef          	jal	80001076 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800010dc:	4719                	li	a4,6
    800010de:	040006b7          	lui	a3,0x4000
    800010e2:	0c000637          	lui	a2,0xc000
    800010e6:	0c0005b7          	lui	a1,0xc000
    800010ea:	8526                	mv	a0,s1
    800010ec:	f8bff0ef          	jal	80001076 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    800010f0:	00006917          	auipc	s2,0x6
    800010f4:	f1090913          	add	s2,s2,-240 # 80007000 <etext>
    800010f8:	4729                	li	a4,10
    800010fa:	80006697          	auipc	a3,0x80006
    800010fe:	f0668693          	add	a3,a3,-250 # 7000 <_entry-0x7fff9000>
    80001102:	4605                	li	a2,1
    80001104:	067e                	sll	a2,a2,0x1f
    80001106:	85b2                	mv	a1,a2
    80001108:	8526                	mv	a0,s1
    8000110a:	f6dff0ef          	jal	80001076 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    8000110e:	4719                	li	a4,6
    80001110:	46c5                	li	a3,17
    80001112:	06ee                	sll	a3,a3,0x1b
    80001114:	412686b3          	sub	a3,a3,s2
    80001118:	864a                	mv	a2,s2
    8000111a:	85ca                	mv	a1,s2
    8000111c:	8526                	mv	a0,s1
    8000111e:	f59ff0ef          	jal	80001076 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001122:	4729                	li	a4,10
    80001124:	6685                	lui	a3,0x1
    80001126:	00005617          	auipc	a2,0x5
    8000112a:	eda60613          	add	a2,a2,-294 # 80006000 <_trampoline>
    8000112e:	040005b7          	lui	a1,0x4000
    80001132:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001134:	05b2                	sll	a1,a1,0xc
    80001136:	8526                	mv	a0,s1
    80001138:	f3fff0ef          	jal	80001076 <kvmmap>
  proc_mapstacks(kpgtbl);
    8000113c:	8526                	mv	a0,s1
    8000113e:	594000ef          	jal	800016d2 <proc_mapstacks>
}
    80001142:	8526                	mv	a0,s1
    80001144:	60e2                	ld	ra,24(sp)
    80001146:	6442                	ld	s0,16(sp)
    80001148:	64a2                	ld	s1,8(sp)
    8000114a:	6902                	ld	s2,0(sp)
    8000114c:	6105                	add	sp,sp,32
    8000114e:	8082                	ret

0000000080001150 <kvminit>:
{
    80001150:	1141                	add	sp,sp,-16
    80001152:	e406                	sd	ra,8(sp)
    80001154:	e022                	sd	s0,0(sp)
    80001156:	0800                	add	s0,sp,16
  kernel_pagetable = kvmmake();
    80001158:	f47ff0ef          	jal	8000109e <kvmmake>
    8000115c:	00006797          	auipc	a5,0x6
    80001160:	7ca7ba23          	sd	a0,2004(a5) # 80007930 <kernel_pagetable>
}
    80001164:	60a2                	ld	ra,8(sp)
    80001166:	6402                	ld	s0,0(sp)
    80001168:	0141                	add	sp,sp,16
    8000116a:	8082                	ret

000000008000116c <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    8000116c:	715d                	add	sp,sp,-80
    8000116e:	e486                	sd	ra,72(sp)
    80001170:	e0a2                	sd	s0,64(sp)
    80001172:	fc26                	sd	s1,56(sp)
    80001174:	f84a                	sd	s2,48(sp)
    80001176:	f44e                	sd	s3,40(sp)
    80001178:	f052                	sd	s4,32(sp)
    8000117a:	ec56                	sd	s5,24(sp)
    8000117c:	e85a                	sd	s6,16(sp)
    8000117e:	e45e                	sd	s7,8(sp)
    80001180:	0880                	add	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001182:	03459793          	sll	a5,a1,0x34
    80001186:	e795                	bnez	a5,800011b2 <uvmunmap+0x46>
    80001188:	8a2a                	mv	s4,a0
    8000118a:	892e                	mv	s2,a1
    8000118c:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    8000118e:	0632                	sll	a2,a2,0xc
    80001190:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    80001194:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001196:	6b05                	lui	s6,0x1
    80001198:	0535ea63          	bltu	a1,s3,800011ec <uvmunmap+0x80>
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
  }
}
    8000119c:	60a6                	ld	ra,72(sp)
    8000119e:	6406                	ld	s0,64(sp)
    800011a0:	74e2                	ld	s1,56(sp)
    800011a2:	7942                	ld	s2,48(sp)
    800011a4:	79a2                	ld	s3,40(sp)
    800011a6:	7a02                	ld	s4,32(sp)
    800011a8:	6ae2                	ld	s5,24(sp)
    800011aa:	6b42                	ld	s6,16(sp)
    800011ac:	6ba2                	ld	s7,8(sp)
    800011ae:	6161                	add	sp,sp,80
    800011b0:	8082                	ret
    panic("uvmunmap: not aligned");
    800011b2:	00006517          	auipc	a0,0x6
    800011b6:	f8650513          	add	a0,a0,-122 # 80007138 <digits+0x100>
    800011ba:	da4ff0ef          	jal	8000075e <panic>
      panic("uvmunmap: walk");
    800011be:	00006517          	auipc	a0,0x6
    800011c2:	f9250513          	add	a0,a0,-110 # 80007150 <digits+0x118>
    800011c6:	d98ff0ef          	jal	8000075e <panic>
      panic("uvmunmap: not mapped");
    800011ca:	00006517          	auipc	a0,0x6
    800011ce:	f9650513          	add	a0,a0,-106 # 80007160 <digits+0x128>
    800011d2:	d8cff0ef          	jal	8000075e <panic>
      panic("uvmunmap: not a leaf");
    800011d6:	00006517          	auipc	a0,0x6
    800011da:	fa250513          	add	a0,a0,-94 # 80007178 <digits+0x140>
    800011de:	d80ff0ef          	jal	8000075e <panic>
    *pte = 0;
    800011e2:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800011e6:	995a                	add	s2,s2,s6
    800011e8:	fb397ae3          	bgeu	s2,s3,8000119c <uvmunmap+0x30>
    if((pte = walk(pagetable, a, 0)) == 0)
    800011ec:	4601                	li	a2,0
    800011ee:	85ca                	mv	a1,s2
    800011f0:	8552                	mv	a0,s4
    800011f2:	cfdff0ef          	jal	80000eee <walk>
    800011f6:	84aa                	mv	s1,a0
    800011f8:	d179                	beqz	a0,800011be <uvmunmap+0x52>
    if((*pte & PTE_V) == 0)
    800011fa:	6108                	ld	a0,0(a0)
    800011fc:	00157793          	and	a5,a0,1
    80001200:	d7e9                	beqz	a5,800011ca <uvmunmap+0x5e>
    if(PTE_FLAGS(*pte) == PTE_V)
    80001202:	3ff57793          	and	a5,a0,1023
    80001206:	fd7788e3          	beq	a5,s7,800011d6 <uvmunmap+0x6a>
    if(do_free){
    8000120a:	fc0a8ce3          	beqz	s5,800011e2 <uvmunmap+0x76>
      uint64 pa = PTE2PA(*pte);
    8000120e:	8129                	srl	a0,a0,0xa
      kfree((void*)pa);
    80001210:	0532                	sll	a0,a0,0xc
    80001212:	fdcff0ef          	jal	800009ee <kfree>
    80001216:	b7f1                	j	800011e2 <uvmunmap+0x76>

0000000080001218 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001218:	1101                	add	sp,sp,-32
    8000121a:	ec06                	sd	ra,24(sp)
    8000121c:	e822                	sd	s0,16(sp)
    8000121e:	e426                	sd	s1,8(sp)
    80001220:	1000                	add	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    80001222:	8afff0ef          	jal	80000ad0 <kalloc>
    80001226:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001228:	c509                	beqz	a0,80001232 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000122a:	6605                	lui	a2,0x1
    8000122c:	4581                	li	a1,0
    8000122e:	a47ff0ef          	jal	80000c74 <memset>
  return pagetable;
}
    80001232:	8526                	mv	a0,s1
    80001234:	60e2                	ld	ra,24(sp)
    80001236:	6442                	ld	s0,16(sp)
    80001238:	64a2                	ld	s1,8(sp)
    8000123a:	6105                	add	sp,sp,32
    8000123c:	8082                	ret

000000008000123e <uvmfirst>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvmfirst(pagetable_t pagetable, uchar *src, uint sz)
{
    8000123e:	7179                	add	sp,sp,-48
    80001240:	f406                	sd	ra,40(sp)
    80001242:	f022                	sd	s0,32(sp)
    80001244:	ec26                	sd	s1,24(sp)
    80001246:	e84a                	sd	s2,16(sp)
    80001248:	e44e                	sd	s3,8(sp)
    8000124a:	e052                	sd	s4,0(sp)
    8000124c:	1800                	add	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    8000124e:	6785                	lui	a5,0x1
    80001250:	04f67063          	bgeu	a2,a5,80001290 <uvmfirst+0x52>
    80001254:	8a2a                	mv	s4,a0
    80001256:	89ae                	mv	s3,a1
    80001258:	84b2                	mv	s1,a2
    panic("uvmfirst: more than a page");
  mem = kalloc();
    8000125a:	877ff0ef          	jal	80000ad0 <kalloc>
    8000125e:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    80001260:	6605                	lui	a2,0x1
    80001262:	4581                	li	a1,0
    80001264:	a11ff0ef          	jal	80000c74 <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    80001268:	4779                	li	a4,30
    8000126a:	86ca                	mv	a3,s2
    8000126c:	6605                	lui	a2,0x1
    8000126e:	4581                	li	a1,0
    80001270:	8552                	mv	a0,s4
    80001272:	d55ff0ef          	jal	80000fc6 <mappages>
  memmove(mem, src, sz);
    80001276:	8626                	mv	a2,s1
    80001278:	85ce                	mv	a1,s3
    8000127a:	854a                	mv	a0,s2
    8000127c:	a55ff0ef          	jal	80000cd0 <memmove>
}
    80001280:	70a2                	ld	ra,40(sp)
    80001282:	7402                	ld	s0,32(sp)
    80001284:	64e2                	ld	s1,24(sp)
    80001286:	6942                	ld	s2,16(sp)
    80001288:	69a2                	ld	s3,8(sp)
    8000128a:	6a02                	ld	s4,0(sp)
    8000128c:	6145                	add	sp,sp,48
    8000128e:	8082                	ret
    panic("uvmfirst: more than a page");
    80001290:	00006517          	auipc	a0,0x6
    80001294:	f0050513          	add	a0,a0,-256 # 80007190 <digits+0x158>
    80001298:	cc6ff0ef          	jal	8000075e <panic>

000000008000129c <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    8000129c:	1101                	add	sp,sp,-32
    8000129e:	ec06                	sd	ra,24(sp)
    800012a0:	e822                	sd	s0,16(sp)
    800012a2:	e426                	sd	s1,8(sp)
    800012a4:	1000                	add	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800012a6:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800012a8:	00b67d63          	bgeu	a2,a1,800012c2 <uvmdealloc+0x26>
    800012ac:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800012ae:	6785                	lui	a5,0x1
    800012b0:	17fd                	add	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012b2:	00f60733          	add	a4,a2,a5
    800012b6:	76fd                	lui	a3,0xfffff
    800012b8:	8f75                	and	a4,a4,a3
    800012ba:	97ae                	add	a5,a5,a1
    800012bc:	8ff5                	and	a5,a5,a3
    800012be:	00f76863          	bltu	a4,a5,800012ce <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800012c2:	8526                	mv	a0,s1
    800012c4:	60e2                	ld	ra,24(sp)
    800012c6:	6442                	ld	s0,16(sp)
    800012c8:	64a2                	ld	s1,8(sp)
    800012ca:	6105                	add	sp,sp,32
    800012cc:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800012ce:	8f99                	sub	a5,a5,a4
    800012d0:	83b1                	srl	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800012d2:	4685                	li	a3,1
    800012d4:	0007861b          	sext.w	a2,a5
    800012d8:	85ba                	mv	a1,a4
    800012da:	e93ff0ef          	jal	8000116c <uvmunmap>
    800012de:	b7d5                	j	800012c2 <uvmdealloc+0x26>

00000000800012e0 <uvmalloc>:
  if(newsz < oldsz)
    800012e0:	08b66963          	bltu	a2,a1,80001372 <uvmalloc+0x92>
{
    800012e4:	7139                	add	sp,sp,-64
    800012e6:	fc06                	sd	ra,56(sp)
    800012e8:	f822                	sd	s0,48(sp)
    800012ea:	f426                	sd	s1,40(sp)
    800012ec:	f04a                	sd	s2,32(sp)
    800012ee:	ec4e                	sd	s3,24(sp)
    800012f0:	e852                	sd	s4,16(sp)
    800012f2:	e456                	sd	s5,8(sp)
    800012f4:	e05a                	sd	s6,0(sp)
    800012f6:	0080                	add	s0,sp,64
    800012f8:	8aaa                	mv	s5,a0
    800012fa:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    800012fc:	6785                	lui	a5,0x1
    800012fe:	17fd                	add	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001300:	95be                	add	a1,a1,a5
    80001302:	77fd                	lui	a5,0xfffff
    80001304:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001308:	06c9f763          	bgeu	s3,a2,80001376 <uvmalloc+0x96>
    8000130c:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    8000130e:	0126eb13          	or	s6,a3,18
    mem = kalloc();
    80001312:	fbeff0ef          	jal	80000ad0 <kalloc>
    80001316:	84aa                	mv	s1,a0
    if(mem == 0){
    80001318:	c11d                	beqz	a0,8000133e <uvmalloc+0x5e>
    memset(mem, 0, PGSIZE);
    8000131a:	6605                	lui	a2,0x1
    8000131c:	4581                	li	a1,0
    8000131e:	957ff0ef          	jal	80000c74 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001322:	875a                	mv	a4,s6
    80001324:	86a6                	mv	a3,s1
    80001326:	6605                	lui	a2,0x1
    80001328:	85ca                	mv	a1,s2
    8000132a:	8556                	mv	a0,s5
    8000132c:	c9bff0ef          	jal	80000fc6 <mappages>
    80001330:	e51d                	bnez	a0,8000135e <uvmalloc+0x7e>
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001332:	6785                	lui	a5,0x1
    80001334:	993e                	add	s2,s2,a5
    80001336:	fd496ee3          	bltu	s2,s4,80001312 <uvmalloc+0x32>
  return newsz;
    8000133a:	8552                	mv	a0,s4
    8000133c:	a039                	j	8000134a <uvmalloc+0x6a>
      uvmdealloc(pagetable, a, oldsz);
    8000133e:	864e                	mv	a2,s3
    80001340:	85ca                	mv	a1,s2
    80001342:	8556                	mv	a0,s5
    80001344:	f59ff0ef          	jal	8000129c <uvmdealloc>
      return 0;
    80001348:	4501                	li	a0,0
}
    8000134a:	70e2                	ld	ra,56(sp)
    8000134c:	7442                	ld	s0,48(sp)
    8000134e:	74a2                	ld	s1,40(sp)
    80001350:	7902                	ld	s2,32(sp)
    80001352:	69e2                	ld	s3,24(sp)
    80001354:	6a42                	ld	s4,16(sp)
    80001356:	6aa2                	ld	s5,8(sp)
    80001358:	6b02                	ld	s6,0(sp)
    8000135a:	6121                	add	sp,sp,64
    8000135c:	8082                	ret
      kfree(mem);
    8000135e:	8526                	mv	a0,s1
    80001360:	e8eff0ef          	jal	800009ee <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001364:	864e                	mv	a2,s3
    80001366:	85ca                	mv	a1,s2
    80001368:	8556                	mv	a0,s5
    8000136a:	f33ff0ef          	jal	8000129c <uvmdealloc>
      return 0;
    8000136e:	4501                	li	a0,0
    80001370:	bfe9                	j	8000134a <uvmalloc+0x6a>
    return oldsz;
    80001372:	852e                	mv	a0,a1
}
    80001374:	8082                	ret
  return newsz;
    80001376:	8532                	mv	a0,a2
    80001378:	bfc9                	j	8000134a <uvmalloc+0x6a>

000000008000137a <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    8000137a:	7179                	add	sp,sp,-48
    8000137c:	f406                	sd	ra,40(sp)
    8000137e:	f022                	sd	s0,32(sp)
    80001380:	ec26                	sd	s1,24(sp)
    80001382:	e84a                	sd	s2,16(sp)
    80001384:	e44e                	sd	s3,8(sp)
    80001386:	e052                	sd	s4,0(sp)
    80001388:	1800                	add	s0,sp,48
    8000138a:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    8000138c:	84aa                	mv	s1,a0
    8000138e:	6905                	lui	s2,0x1
    80001390:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001392:	4985                	li	s3,1
    80001394:	a819                	j	800013aa <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    80001396:	83a9                	srl	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001398:	00c79513          	sll	a0,a5,0xc
    8000139c:	fdfff0ef          	jal	8000137a <freewalk>
      pagetable[i] = 0;
    800013a0:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    800013a4:	04a1                	add	s1,s1,8
    800013a6:	01248f63          	beq	s1,s2,800013c4 <freewalk+0x4a>
    pte_t pte = pagetable[i];
    800013aa:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800013ac:	00f7f713          	and	a4,a5,15
    800013b0:	ff3703e3          	beq	a4,s3,80001396 <freewalk+0x1c>
    } else if(pte & PTE_V){
    800013b4:	8b85                	and	a5,a5,1
    800013b6:	d7fd                	beqz	a5,800013a4 <freewalk+0x2a>
      panic("freewalk: leaf");
    800013b8:	00006517          	auipc	a0,0x6
    800013bc:	df850513          	add	a0,a0,-520 # 800071b0 <digits+0x178>
    800013c0:	b9eff0ef          	jal	8000075e <panic>
    }
  }
  kfree((void*)pagetable);
    800013c4:	8552                	mv	a0,s4
    800013c6:	e28ff0ef          	jal	800009ee <kfree>
}
    800013ca:	70a2                	ld	ra,40(sp)
    800013cc:	7402                	ld	s0,32(sp)
    800013ce:	64e2                	ld	s1,24(sp)
    800013d0:	6942                	ld	s2,16(sp)
    800013d2:	69a2                	ld	s3,8(sp)
    800013d4:	6a02                	ld	s4,0(sp)
    800013d6:	6145                	add	sp,sp,48
    800013d8:	8082                	ret

00000000800013da <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800013da:	1101                	add	sp,sp,-32
    800013dc:	ec06                	sd	ra,24(sp)
    800013de:	e822                	sd	s0,16(sp)
    800013e0:	e426                	sd	s1,8(sp)
    800013e2:	1000                	add	s0,sp,32
    800013e4:	84aa                	mv	s1,a0
  if(sz > 0)
    800013e6:	e989                	bnez	a1,800013f8 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    800013e8:	8526                	mv	a0,s1
    800013ea:	f91ff0ef          	jal	8000137a <freewalk>
}
    800013ee:	60e2                	ld	ra,24(sp)
    800013f0:	6442                	ld	s0,16(sp)
    800013f2:	64a2                	ld	s1,8(sp)
    800013f4:	6105                	add	sp,sp,32
    800013f6:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800013f8:	6785                	lui	a5,0x1
    800013fa:	17fd                	add	a5,a5,-1 # fff <_entry-0x7ffff001>
    800013fc:	95be                	add	a1,a1,a5
    800013fe:	4685                	li	a3,1
    80001400:	00c5d613          	srl	a2,a1,0xc
    80001404:	4581                	li	a1,0
    80001406:	d67ff0ef          	jal	8000116c <uvmunmap>
    8000140a:	bff9                	j	800013e8 <uvmfree+0xe>

000000008000140c <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    8000140c:	c65d                	beqz	a2,800014ba <uvmcopy+0xae>
{
    8000140e:	715d                	add	sp,sp,-80
    80001410:	e486                	sd	ra,72(sp)
    80001412:	e0a2                	sd	s0,64(sp)
    80001414:	fc26                	sd	s1,56(sp)
    80001416:	f84a                	sd	s2,48(sp)
    80001418:	f44e                	sd	s3,40(sp)
    8000141a:	f052                	sd	s4,32(sp)
    8000141c:	ec56                	sd	s5,24(sp)
    8000141e:	e85a                	sd	s6,16(sp)
    80001420:	e45e                	sd	s7,8(sp)
    80001422:	0880                	add	s0,sp,80
    80001424:	8b2a                	mv	s6,a0
    80001426:	8aae                	mv	s5,a1
    80001428:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    8000142a:	4981                	li	s3,0
    if((pte = walk(old, i, 0)) == 0)
    8000142c:	4601                	li	a2,0
    8000142e:	85ce                	mv	a1,s3
    80001430:	855a                	mv	a0,s6
    80001432:	abdff0ef          	jal	80000eee <walk>
    80001436:	c121                	beqz	a0,80001476 <uvmcopy+0x6a>
      panic("uvmcopy: pte should exist");
    if((*pte & PTE_V) == 0)
    80001438:	6118                	ld	a4,0(a0)
    8000143a:	00177793          	and	a5,a4,1
    8000143e:	c3b1                	beqz	a5,80001482 <uvmcopy+0x76>
      panic("uvmcopy: page not present");
    pa = PTE2PA(*pte);
    80001440:	00a75593          	srl	a1,a4,0xa
    80001444:	00c59b93          	sll	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    80001448:	3ff77493          	and	s1,a4,1023
    if((mem = kalloc()) == 0)
    8000144c:	e84ff0ef          	jal	80000ad0 <kalloc>
    80001450:	892a                	mv	s2,a0
    80001452:	c129                	beqz	a0,80001494 <uvmcopy+0x88>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    80001454:	6605                	lui	a2,0x1
    80001456:	85de                	mv	a1,s7
    80001458:	879ff0ef          	jal	80000cd0 <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    8000145c:	8726                	mv	a4,s1
    8000145e:	86ca                	mv	a3,s2
    80001460:	6605                	lui	a2,0x1
    80001462:	85ce                	mv	a1,s3
    80001464:	8556                	mv	a0,s5
    80001466:	b61ff0ef          	jal	80000fc6 <mappages>
    8000146a:	e115                	bnez	a0,8000148e <uvmcopy+0x82>
  for(i = 0; i < sz; i += PGSIZE){
    8000146c:	6785                	lui	a5,0x1
    8000146e:	99be                	add	s3,s3,a5
    80001470:	fb49eee3          	bltu	s3,s4,8000142c <uvmcopy+0x20>
    80001474:	a805                	j	800014a4 <uvmcopy+0x98>
      panic("uvmcopy: pte should exist");
    80001476:	00006517          	auipc	a0,0x6
    8000147a:	d4a50513          	add	a0,a0,-694 # 800071c0 <digits+0x188>
    8000147e:	ae0ff0ef          	jal	8000075e <panic>
      panic("uvmcopy: page not present");
    80001482:	00006517          	auipc	a0,0x6
    80001486:	d5e50513          	add	a0,a0,-674 # 800071e0 <digits+0x1a8>
    8000148a:	ad4ff0ef          	jal	8000075e <panic>
      kfree(mem);
    8000148e:	854a                	mv	a0,s2
    80001490:	d5eff0ef          	jal	800009ee <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001494:	4685                	li	a3,1
    80001496:	00c9d613          	srl	a2,s3,0xc
    8000149a:	4581                	li	a1,0
    8000149c:	8556                	mv	a0,s5
    8000149e:	ccfff0ef          	jal	8000116c <uvmunmap>
  return -1;
    800014a2:	557d                	li	a0,-1
}
    800014a4:	60a6                	ld	ra,72(sp)
    800014a6:	6406                	ld	s0,64(sp)
    800014a8:	74e2                	ld	s1,56(sp)
    800014aa:	7942                	ld	s2,48(sp)
    800014ac:	79a2                	ld	s3,40(sp)
    800014ae:	7a02                	ld	s4,32(sp)
    800014b0:	6ae2                	ld	s5,24(sp)
    800014b2:	6b42                	ld	s6,16(sp)
    800014b4:	6ba2                	ld	s7,8(sp)
    800014b6:	6161                	add	sp,sp,80
    800014b8:	8082                	ret
  return 0;
    800014ba:	4501                	li	a0,0
}
    800014bc:	8082                	ret

00000000800014be <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800014be:	1141                	add	sp,sp,-16
    800014c0:	e406                	sd	ra,8(sp)
    800014c2:	e022                	sd	s0,0(sp)
    800014c4:	0800                	add	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    800014c6:	4601                	li	a2,0
    800014c8:	a27ff0ef          	jal	80000eee <walk>
  if(pte == 0)
    800014cc:	c901                	beqz	a0,800014dc <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800014ce:	611c                	ld	a5,0(a0)
    800014d0:	9bbd                	and	a5,a5,-17
    800014d2:	e11c                	sd	a5,0(a0)
}
    800014d4:	60a2                	ld	ra,8(sp)
    800014d6:	6402                	ld	s0,0(sp)
    800014d8:	0141                	add	sp,sp,16
    800014da:	8082                	ret
    panic("uvmclear");
    800014dc:	00006517          	auipc	a0,0x6
    800014e0:	d2450513          	add	a0,a0,-732 # 80007200 <digits+0x1c8>
    800014e4:	a7aff0ef          	jal	8000075e <panic>

00000000800014e8 <copyout>:
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;
  pte_t *pte;

  while(len > 0){
    800014e8:	c6c9                	beqz	a3,80001572 <copyout+0x8a>
{
    800014ea:	711d                	add	sp,sp,-96
    800014ec:	ec86                	sd	ra,88(sp)
    800014ee:	e8a2                	sd	s0,80(sp)
    800014f0:	e4a6                	sd	s1,72(sp)
    800014f2:	e0ca                	sd	s2,64(sp)
    800014f4:	fc4e                	sd	s3,56(sp)
    800014f6:	f852                	sd	s4,48(sp)
    800014f8:	f456                	sd	s5,40(sp)
    800014fa:	f05a                	sd	s6,32(sp)
    800014fc:	ec5e                	sd	s7,24(sp)
    800014fe:	e862                	sd	s8,16(sp)
    80001500:	e466                	sd	s9,8(sp)
    80001502:	e06a                	sd	s10,0(sp)
    80001504:	1080                	add	s0,sp,96
    80001506:	8baa                	mv	s7,a0
    80001508:	8aae                	mv	s5,a1
    8000150a:	8b32                	mv	s6,a2
    8000150c:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    8000150e:	74fd                	lui	s1,0xfffff
    80001510:	8ced                	and	s1,s1,a1
    if(va0 >= MAXVA)
    80001512:	57fd                	li	a5,-1
    80001514:	83e9                	srl	a5,a5,0x1a
    80001516:	0697e063          	bltu	a5,s1,80001576 <copyout+0x8e>
      return -1;
    pte = walk(pagetable, va0, 0);
    if(pte == 0 || (*pte & PTE_V) == 0 || (*pte & PTE_U) == 0 ||
    8000151a:	4cd5                	li	s9,21
    8000151c:	6d05                	lui	s10,0x1
    if(va0 >= MAXVA)
    8000151e:	8c3e                	mv	s8,a5
    80001520:	a025                	j	80001548 <copyout+0x60>
       (*pte & PTE_W) == 0)
      return -1;
    pa0 = PTE2PA(*pte);
    80001522:	83a9                	srl	a5,a5,0xa
    80001524:	07b2                	sll	a5,a5,0xc
    n = PGSIZE - (dstva - va0);
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001526:	409a8533          	sub	a0,s5,s1
    8000152a:	0009061b          	sext.w	a2,s2
    8000152e:	85da                	mv	a1,s6
    80001530:	953e                	add	a0,a0,a5
    80001532:	f9eff0ef          	jal	80000cd0 <memmove>

    len -= n;
    80001536:	412989b3          	sub	s3,s3,s2
    src += n;
    8000153a:	9b4a                	add	s6,s6,s2
  while(len > 0){
    8000153c:	02098963          	beqz	s3,8000156e <copyout+0x86>
    if(va0 >= MAXVA)
    80001540:	034c6d63          	bltu	s8,s4,8000157a <copyout+0x92>
    va0 = PGROUNDDOWN(dstva);
    80001544:	84d2                	mv	s1,s4
    dstva = va0 + PGSIZE;
    80001546:	8ad2                	mv	s5,s4
    pte = walk(pagetable, va0, 0);
    80001548:	4601                	li	a2,0
    8000154a:	85a6                	mv	a1,s1
    8000154c:	855e                	mv	a0,s7
    8000154e:	9a1ff0ef          	jal	80000eee <walk>
    if(pte == 0 || (*pte & PTE_V) == 0 || (*pte & PTE_U) == 0 ||
    80001552:	c515                	beqz	a0,8000157e <copyout+0x96>
    80001554:	611c                	ld	a5,0(a0)
    80001556:	0157f713          	and	a4,a5,21
    8000155a:	05971163          	bne	a4,s9,8000159c <copyout+0xb4>
    n = PGSIZE - (dstva - va0);
    8000155e:	01a48a33          	add	s4,s1,s10
    80001562:	415a0933          	sub	s2,s4,s5
    80001566:	fb29fee3          	bgeu	s3,s2,80001522 <copyout+0x3a>
    8000156a:	894e                	mv	s2,s3
    8000156c:	bf5d                	j	80001522 <copyout+0x3a>
  }
  return 0;
    8000156e:	4501                	li	a0,0
    80001570:	a801                	j	80001580 <copyout+0x98>
    80001572:	4501                	li	a0,0
}
    80001574:	8082                	ret
      return -1;
    80001576:	557d                	li	a0,-1
    80001578:	a021                	j	80001580 <copyout+0x98>
    8000157a:	557d                	li	a0,-1
    8000157c:	a011                	j	80001580 <copyout+0x98>
      return -1;
    8000157e:	557d                	li	a0,-1
}
    80001580:	60e6                	ld	ra,88(sp)
    80001582:	6446                	ld	s0,80(sp)
    80001584:	64a6                	ld	s1,72(sp)
    80001586:	6906                	ld	s2,64(sp)
    80001588:	79e2                	ld	s3,56(sp)
    8000158a:	7a42                	ld	s4,48(sp)
    8000158c:	7aa2                	ld	s5,40(sp)
    8000158e:	7b02                	ld	s6,32(sp)
    80001590:	6be2                	ld	s7,24(sp)
    80001592:	6c42                	ld	s8,16(sp)
    80001594:	6ca2                	ld	s9,8(sp)
    80001596:	6d02                	ld	s10,0(sp)
    80001598:	6125                	add	sp,sp,96
    8000159a:	8082                	ret
      return -1;
    8000159c:	557d                	li	a0,-1
    8000159e:	b7cd                	j	80001580 <copyout+0x98>

00000000800015a0 <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    800015a0:	c6a5                	beqz	a3,80001608 <copyin+0x68>
{
    800015a2:	715d                	add	sp,sp,-80
    800015a4:	e486                	sd	ra,72(sp)
    800015a6:	e0a2                	sd	s0,64(sp)
    800015a8:	fc26                	sd	s1,56(sp)
    800015aa:	f84a                	sd	s2,48(sp)
    800015ac:	f44e                	sd	s3,40(sp)
    800015ae:	f052                	sd	s4,32(sp)
    800015b0:	ec56                	sd	s5,24(sp)
    800015b2:	e85a                	sd	s6,16(sp)
    800015b4:	e45e                	sd	s7,8(sp)
    800015b6:	e062                	sd	s8,0(sp)
    800015b8:	0880                	add	s0,sp,80
    800015ba:	8b2a                	mv	s6,a0
    800015bc:	8a2e                	mv	s4,a1
    800015be:	8c32                	mv	s8,a2
    800015c0:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    800015c2:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    800015c4:	6a85                	lui	s5,0x1
    800015c6:	a00d                	j	800015e8 <copyin+0x48>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800015c8:	018505b3          	add	a1,a0,s8
    800015cc:	0004861b          	sext.w	a2,s1
    800015d0:	412585b3          	sub	a1,a1,s2
    800015d4:	8552                	mv	a0,s4
    800015d6:	efaff0ef          	jal	80000cd0 <memmove>

    len -= n;
    800015da:	409989b3          	sub	s3,s3,s1
    dst += n;
    800015de:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    800015e0:	01590c33          	add	s8,s2,s5
  while(len > 0){
    800015e4:	02098063          	beqz	s3,80001604 <copyin+0x64>
    va0 = PGROUNDDOWN(srcva);
    800015e8:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    800015ec:	85ca                	mv	a1,s2
    800015ee:	855a                	mv	a0,s6
    800015f0:	999ff0ef          	jal	80000f88 <walkaddr>
    if(pa0 == 0)
    800015f4:	cd01                	beqz	a0,8000160c <copyin+0x6c>
    n = PGSIZE - (srcva - va0);
    800015f6:	418904b3          	sub	s1,s2,s8
    800015fa:	94d6                	add	s1,s1,s5
    800015fc:	fc99f6e3          	bgeu	s3,s1,800015c8 <copyin+0x28>
    80001600:	84ce                	mv	s1,s3
    80001602:	b7d9                	j	800015c8 <copyin+0x28>
  }
  return 0;
    80001604:	4501                	li	a0,0
    80001606:	a021                	j	8000160e <copyin+0x6e>
    80001608:	4501                	li	a0,0
}
    8000160a:	8082                	ret
      return -1;
    8000160c:	557d                	li	a0,-1
}
    8000160e:	60a6                	ld	ra,72(sp)
    80001610:	6406                	ld	s0,64(sp)
    80001612:	74e2                	ld	s1,56(sp)
    80001614:	7942                	ld	s2,48(sp)
    80001616:	79a2                	ld	s3,40(sp)
    80001618:	7a02                	ld	s4,32(sp)
    8000161a:	6ae2                	ld	s5,24(sp)
    8000161c:	6b42                	ld	s6,16(sp)
    8000161e:	6ba2                	ld	s7,8(sp)
    80001620:	6c02                	ld	s8,0(sp)
    80001622:	6161                	add	sp,sp,80
    80001624:	8082                	ret

0000000080001626 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80001626:	c2cd                	beqz	a3,800016c8 <copyinstr+0xa2>
{
    80001628:	715d                	add	sp,sp,-80
    8000162a:	e486                	sd	ra,72(sp)
    8000162c:	e0a2                	sd	s0,64(sp)
    8000162e:	fc26                	sd	s1,56(sp)
    80001630:	f84a                	sd	s2,48(sp)
    80001632:	f44e                	sd	s3,40(sp)
    80001634:	f052                	sd	s4,32(sp)
    80001636:	ec56                	sd	s5,24(sp)
    80001638:	e85a                	sd	s6,16(sp)
    8000163a:	e45e                	sd	s7,8(sp)
    8000163c:	0880                	add	s0,sp,80
    8000163e:	8a2a                	mv	s4,a0
    80001640:	8b2e                	mv	s6,a1
    80001642:	8bb2                	mv	s7,a2
    80001644:	84b6                	mv	s1,a3
    va0 = PGROUNDDOWN(srcva);
    80001646:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80001648:	6985                	lui	s3,0x1
    8000164a:	a02d                	j	80001674 <copyinstr+0x4e>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    8000164c:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    80001650:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001652:	37fd                	addw	a5,a5,-1
    80001654:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    80001658:	60a6                	ld	ra,72(sp)
    8000165a:	6406                	ld	s0,64(sp)
    8000165c:	74e2                	ld	s1,56(sp)
    8000165e:	7942                	ld	s2,48(sp)
    80001660:	79a2                	ld	s3,40(sp)
    80001662:	7a02                	ld	s4,32(sp)
    80001664:	6ae2                	ld	s5,24(sp)
    80001666:	6b42                	ld	s6,16(sp)
    80001668:	6ba2                	ld	s7,8(sp)
    8000166a:	6161                	add	sp,sp,80
    8000166c:	8082                	ret
    srcva = va0 + PGSIZE;
    8000166e:	01390bb3          	add	s7,s2,s3
  while(got_null == 0 && max > 0){
    80001672:	c4b9                	beqz	s1,800016c0 <copyinstr+0x9a>
    va0 = PGROUNDDOWN(srcva);
    80001674:	015bf933          	and	s2,s7,s5
    pa0 = walkaddr(pagetable, va0);
    80001678:	85ca                	mv	a1,s2
    8000167a:	8552                	mv	a0,s4
    8000167c:	90dff0ef          	jal	80000f88 <walkaddr>
    if(pa0 == 0)
    80001680:	c131                	beqz	a0,800016c4 <copyinstr+0x9e>
    n = PGSIZE - (srcva - va0);
    80001682:	417906b3          	sub	a3,s2,s7
    80001686:	96ce                	add	a3,a3,s3
    80001688:	00d4f363          	bgeu	s1,a3,8000168e <copyinstr+0x68>
    8000168c:	86a6                	mv	a3,s1
    char *p = (char *) (pa0 + (srcva - va0));
    8000168e:	955e                	add	a0,a0,s7
    80001690:	41250533          	sub	a0,a0,s2
    while(n > 0){
    80001694:	dee9                	beqz	a3,8000166e <copyinstr+0x48>
    80001696:	87da                	mv	a5,s6
    80001698:	885a                	mv	a6,s6
      if(*p == '\0'){
    8000169a:	41650633          	sub	a2,a0,s6
    while(n > 0){
    8000169e:	96da                	add	a3,a3,s6
    800016a0:	85be                	mv	a1,a5
      if(*p == '\0'){
    800016a2:	00f60733          	add	a4,a2,a5
    800016a6:	00074703          	lbu	a4,0(a4)
    800016aa:	d34d                	beqz	a4,8000164c <copyinstr+0x26>
        *dst = *p;
    800016ac:	00e78023          	sb	a4,0(a5)
      dst++;
    800016b0:	0785                	add	a5,a5,1
    while(n > 0){
    800016b2:	fed797e3          	bne	a5,a3,800016a0 <copyinstr+0x7a>
    800016b6:	14fd                	add	s1,s1,-1 # ffffffffffffefff <end+0xffffffff7ffde37f>
    800016b8:	94c2                	add	s1,s1,a6
      --max;
    800016ba:	8c8d                	sub	s1,s1,a1
      dst++;
    800016bc:	8b3e                	mv	s6,a5
    800016be:	bf45                	j	8000166e <copyinstr+0x48>
    800016c0:	4781                	li	a5,0
    800016c2:	bf41                	j	80001652 <copyinstr+0x2c>
      return -1;
    800016c4:	557d                	li	a0,-1
    800016c6:	bf49                	j	80001658 <copyinstr+0x32>
  int got_null = 0;
    800016c8:	4781                	li	a5,0
  if(got_null){
    800016ca:	37fd                	addw	a5,a5,-1
    800016cc:	0007851b          	sext.w	a0,a5
}
    800016d0:	8082                	ret

00000000800016d2 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800016d2:	7139                	add	sp,sp,-64
    800016d4:	fc06                	sd	ra,56(sp)
    800016d6:	f822                	sd	s0,48(sp)
    800016d8:	f426                	sd	s1,40(sp)
    800016da:	f04a                	sd	s2,32(sp)
    800016dc:	ec4e                	sd	s3,24(sp)
    800016de:	e852                	sd	s4,16(sp)
    800016e0:	e456                	sd	s5,8(sp)
    800016e2:	e05a                	sd	s6,0(sp)
    800016e4:	0080                	add	s0,sp,64
    800016e6:	89aa                	mv	s3,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    800016e8:	0000e497          	auipc	s1,0xe
    800016ec:	7b848493          	add	s1,s1,1976 # 8000fea0 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    800016f0:	8b26                	mv	s6,s1
    800016f2:	00006a97          	auipc	s5,0x6
    800016f6:	90ea8a93          	add	s5,s5,-1778 # 80007000 <etext>
    800016fa:	04000937          	lui	s2,0x4000
    800016fe:	197d                	add	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001700:	0932                	sll	s2,s2,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001702:	00014a17          	auipc	s4,0x14
    80001706:	19ea0a13          	add	s4,s4,414 # 800158a0 <tickslock>
    char *pa = kalloc();
    8000170a:	bc6ff0ef          	jal	80000ad0 <kalloc>
    8000170e:	862a                	mv	a2,a0
    if(pa == 0)
    80001710:	c121                	beqz	a0,80001750 <proc_mapstacks+0x7e>
    uint64 va = KSTACK((int) (p - proc));
    80001712:	416485b3          	sub	a1,s1,s6
    80001716:	858d                	sra	a1,a1,0x3
    80001718:	000ab783          	ld	a5,0(s5)
    8000171c:	02f585b3          	mul	a1,a1,a5
    80001720:	2585                	addw	a1,a1,1
    80001722:	00d5959b          	sllw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001726:	4719                	li	a4,6
    80001728:	6685                	lui	a3,0x1
    8000172a:	40b905b3          	sub	a1,s2,a1
    8000172e:	854e                	mv	a0,s3
    80001730:	947ff0ef          	jal	80001076 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001734:	16848493          	add	s1,s1,360
    80001738:	fd4499e3          	bne	s1,s4,8000170a <proc_mapstacks+0x38>
  }
}
    8000173c:	70e2                	ld	ra,56(sp)
    8000173e:	7442                	ld	s0,48(sp)
    80001740:	74a2                	ld	s1,40(sp)
    80001742:	7902                	ld	s2,32(sp)
    80001744:	69e2                	ld	s3,24(sp)
    80001746:	6a42                	ld	s4,16(sp)
    80001748:	6aa2                	ld	s5,8(sp)
    8000174a:	6b02                	ld	s6,0(sp)
    8000174c:	6121                	add	sp,sp,64
    8000174e:	8082                	ret
      panic("kalloc");
    80001750:	00006517          	auipc	a0,0x6
    80001754:	ac050513          	add	a0,a0,-1344 # 80007210 <digits+0x1d8>
    80001758:	806ff0ef          	jal	8000075e <panic>

000000008000175c <procinit>:

// initialize the proc table.
void
procinit(void)
{
    8000175c:	7139                	add	sp,sp,-64
    8000175e:	fc06                	sd	ra,56(sp)
    80001760:	f822                	sd	s0,48(sp)
    80001762:	f426                	sd	s1,40(sp)
    80001764:	f04a                	sd	s2,32(sp)
    80001766:	ec4e                	sd	s3,24(sp)
    80001768:	e852                	sd	s4,16(sp)
    8000176a:	e456                	sd	s5,8(sp)
    8000176c:	e05a                	sd	s6,0(sp)
    8000176e:	0080                	add	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001770:	00006597          	auipc	a1,0x6
    80001774:	aa858593          	add	a1,a1,-1368 # 80007218 <digits+0x1e0>
    80001778:	0000e517          	auipc	a0,0xe
    8000177c:	2f850513          	add	a0,a0,760 # 8000fa70 <pid_lock>
    80001780:	ba0ff0ef          	jal	80000b20 <initlock>
  initlock(&wait_lock, "wait_lock");
    80001784:	00006597          	auipc	a1,0x6
    80001788:	a9c58593          	add	a1,a1,-1380 # 80007220 <digits+0x1e8>
    8000178c:	0000e517          	auipc	a0,0xe
    80001790:	2fc50513          	add	a0,a0,764 # 8000fa88 <wait_lock>
    80001794:	b8cff0ef          	jal	80000b20 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001798:	0000e497          	auipc	s1,0xe
    8000179c:	70848493          	add	s1,s1,1800 # 8000fea0 <proc>
      initlock(&p->lock, "proc");
    800017a0:	00006b17          	auipc	s6,0x6
    800017a4:	a90b0b13          	add	s6,s6,-1392 # 80007230 <digits+0x1f8>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    800017a8:	8aa6                	mv	s5,s1
    800017aa:	00006a17          	auipc	s4,0x6
    800017ae:	856a0a13          	add	s4,s4,-1962 # 80007000 <etext>
    800017b2:	04000937          	lui	s2,0x4000
    800017b6:	197d                	add	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    800017b8:	0932                	sll	s2,s2,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    800017ba:	00014997          	auipc	s3,0x14
    800017be:	0e698993          	add	s3,s3,230 # 800158a0 <tickslock>
      initlock(&p->lock, "proc");
    800017c2:	85da                	mv	a1,s6
    800017c4:	8526                	mv	a0,s1
    800017c6:	b5aff0ef          	jal	80000b20 <initlock>
      p->state = UNUSED;
    800017ca:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    800017ce:	415487b3          	sub	a5,s1,s5
    800017d2:	878d                	sra	a5,a5,0x3
    800017d4:	000a3703          	ld	a4,0(s4)
    800017d8:	02e787b3          	mul	a5,a5,a4
    800017dc:	2785                	addw	a5,a5,1
    800017de:	00d7979b          	sllw	a5,a5,0xd
    800017e2:	40f907b3          	sub	a5,s2,a5
    800017e6:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    800017e8:	16848493          	add	s1,s1,360
    800017ec:	fd349be3          	bne	s1,s3,800017c2 <procinit+0x66>
  }
}
    800017f0:	70e2                	ld	ra,56(sp)
    800017f2:	7442                	ld	s0,48(sp)
    800017f4:	74a2                	ld	s1,40(sp)
    800017f6:	7902                	ld	s2,32(sp)
    800017f8:	69e2                	ld	s3,24(sp)
    800017fa:	6a42                	ld	s4,16(sp)
    800017fc:	6aa2                	ld	s5,8(sp)
    800017fe:	6b02                	ld	s6,0(sp)
    80001800:	6121                	add	sp,sp,64
    80001802:	8082                	ret

0000000080001804 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001804:	1141                	add	sp,sp,-16
    80001806:	e422                	sd	s0,8(sp)
    80001808:	0800                	add	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    8000180a:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    8000180c:	2501                	sext.w	a0,a0
    8000180e:	6422                	ld	s0,8(sp)
    80001810:	0141                	add	sp,sp,16
    80001812:	8082                	ret

0000000080001814 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80001814:	1141                	add	sp,sp,-16
    80001816:	e422                	sd	s0,8(sp)
    80001818:	0800                	add	s0,sp,16
    8000181a:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    8000181c:	2781                	sext.w	a5,a5
    8000181e:	079e                	sll	a5,a5,0x7
  return c;
}
    80001820:	0000e517          	auipc	a0,0xe
    80001824:	28050513          	add	a0,a0,640 # 8000faa0 <cpus>
    80001828:	953e                	add	a0,a0,a5
    8000182a:	6422                	ld	s0,8(sp)
    8000182c:	0141                	add	sp,sp,16
    8000182e:	8082                	ret

0000000080001830 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    80001830:	1101                	add	sp,sp,-32
    80001832:	ec06                	sd	ra,24(sp)
    80001834:	e822                	sd	s0,16(sp)
    80001836:	e426                	sd	s1,8(sp)
    80001838:	1000                	add	s0,sp,32
  push_off();
    8000183a:	b26ff0ef          	jal	80000b60 <push_off>
    8000183e:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001840:	2781                	sext.w	a5,a5
    80001842:	079e                	sll	a5,a5,0x7
    80001844:	0000e717          	auipc	a4,0xe
    80001848:	22c70713          	add	a4,a4,556 # 8000fa70 <pid_lock>
    8000184c:	97ba                	add	a5,a5,a4
    8000184e:	7b84                	ld	s1,48(a5)
  pop_off();
    80001850:	b94ff0ef          	jal	80000be4 <pop_off>
  return p;
}
    80001854:	8526                	mv	a0,s1
    80001856:	60e2                	ld	ra,24(sp)
    80001858:	6442                	ld	s0,16(sp)
    8000185a:	64a2                	ld	s1,8(sp)
    8000185c:	6105                	add	sp,sp,32
    8000185e:	8082                	ret

0000000080001860 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001860:	1141                	add	sp,sp,-16
    80001862:	e406                	sd	ra,8(sp)
    80001864:	e022                	sd	s0,0(sp)
    80001866:	0800                	add	s0,sp,16
  static int first = 1;

  // Still holding p->lock from scheduler.
  release(&myproc()->lock);
    80001868:	fc9ff0ef          	jal	80001830 <myproc>
    8000186c:	bccff0ef          	jal	80000c38 <release>

  if (first) {
    80001870:	00006797          	auipc	a5,0x6
    80001874:	0507a783          	lw	a5,80(a5) # 800078c0 <first.1>
    80001878:	e799                	bnez	a5,80001886 <forkret+0x26>
    first = 0;
    // ensure other cores see first=0.
    __sync_synchronize();
  }

  usertrapret();
    8000187a:	2bd000ef          	jal	80002336 <usertrapret>
}
    8000187e:	60a2                	ld	ra,8(sp)
    80001880:	6402                	ld	s0,0(sp)
    80001882:	0141                	add	sp,sp,16
    80001884:	8082                	ret
    fsinit(ROOTDEV);
    80001886:	4505                	li	a0,1
    80001888:	6cc010ef          	jal	80002f54 <fsinit>
    first = 0;
    8000188c:	00006797          	auipc	a5,0x6
    80001890:	0207aa23          	sw	zero,52(a5) # 800078c0 <first.1>
    __sync_synchronize();
    80001894:	0ff0000f          	fence
    80001898:	b7cd                	j	8000187a <forkret+0x1a>

000000008000189a <allocpid>:
{
    8000189a:	1101                	add	sp,sp,-32
    8000189c:	ec06                	sd	ra,24(sp)
    8000189e:	e822                	sd	s0,16(sp)
    800018a0:	e426                	sd	s1,8(sp)
    800018a2:	e04a                	sd	s2,0(sp)
    800018a4:	1000                	add	s0,sp,32
  acquire(&pid_lock);
    800018a6:	0000e917          	auipc	s2,0xe
    800018aa:	1ca90913          	add	s2,s2,458 # 8000fa70 <pid_lock>
    800018ae:	854a                	mv	a0,s2
    800018b0:	af0ff0ef          	jal	80000ba0 <acquire>
  pid = nextpid;
    800018b4:	00006797          	auipc	a5,0x6
    800018b8:	01078793          	add	a5,a5,16 # 800078c4 <nextpid>
    800018bc:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    800018be:	0014871b          	addw	a4,s1,1
    800018c2:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    800018c4:	854a                	mv	a0,s2
    800018c6:	b72ff0ef          	jal	80000c38 <release>
}
    800018ca:	8526                	mv	a0,s1
    800018cc:	60e2                	ld	ra,24(sp)
    800018ce:	6442                	ld	s0,16(sp)
    800018d0:	64a2                	ld	s1,8(sp)
    800018d2:	6902                	ld	s2,0(sp)
    800018d4:	6105                	add	sp,sp,32
    800018d6:	8082                	ret

00000000800018d8 <proc_pagetable>:
{
    800018d8:	1101                	add	sp,sp,-32
    800018da:	ec06                	sd	ra,24(sp)
    800018dc:	e822                	sd	s0,16(sp)
    800018de:	e426                	sd	s1,8(sp)
    800018e0:	e04a                	sd	s2,0(sp)
    800018e2:	1000                	add	s0,sp,32
    800018e4:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    800018e6:	933ff0ef          	jal	80001218 <uvmcreate>
    800018ea:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800018ec:	cd05                	beqz	a0,80001924 <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    800018ee:	4729                	li	a4,10
    800018f0:	00004697          	auipc	a3,0x4
    800018f4:	71068693          	add	a3,a3,1808 # 80006000 <_trampoline>
    800018f8:	6605                	lui	a2,0x1
    800018fa:	040005b7          	lui	a1,0x4000
    800018fe:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001900:	05b2                	sll	a1,a1,0xc
    80001902:	ec4ff0ef          	jal	80000fc6 <mappages>
    80001906:	02054663          	bltz	a0,80001932 <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    8000190a:	4719                	li	a4,6
    8000190c:	05893683          	ld	a3,88(s2)
    80001910:	6605                	lui	a2,0x1
    80001912:	020005b7          	lui	a1,0x2000
    80001916:	15fd                	add	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001918:	05b6                	sll	a1,a1,0xd
    8000191a:	8526                	mv	a0,s1
    8000191c:	eaaff0ef          	jal	80000fc6 <mappages>
    80001920:	00054f63          	bltz	a0,8000193e <proc_pagetable+0x66>
}
    80001924:	8526                	mv	a0,s1
    80001926:	60e2                	ld	ra,24(sp)
    80001928:	6442                	ld	s0,16(sp)
    8000192a:	64a2                	ld	s1,8(sp)
    8000192c:	6902                	ld	s2,0(sp)
    8000192e:	6105                	add	sp,sp,32
    80001930:	8082                	ret
    uvmfree(pagetable, 0);
    80001932:	4581                	li	a1,0
    80001934:	8526                	mv	a0,s1
    80001936:	aa5ff0ef          	jal	800013da <uvmfree>
    return 0;
    8000193a:	4481                	li	s1,0
    8000193c:	b7e5                	j	80001924 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    8000193e:	4681                	li	a3,0
    80001940:	4605                	li	a2,1
    80001942:	040005b7          	lui	a1,0x4000
    80001946:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001948:	05b2                	sll	a1,a1,0xc
    8000194a:	8526                	mv	a0,s1
    8000194c:	821ff0ef          	jal	8000116c <uvmunmap>
    uvmfree(pagetable, 0);
    80001950:	4581                	li	a1,0
    80001952:	8526                	mv	a0,s1
    80001954:	a87ff0ef          	jal	800013da <uvmfree>
    return 0;
    80001958:	4481                	li	s1,0
    8000195a:	b7e9                	j	80001924 <proc_pagetable+0x4c>

000000008000195c <proc_freepagetable>:
{
    8000195c:	1101                	add	sp,sp,-32
    8000195e:	ec06                	sd	ra,24(sp)
    80001960:	e822                	sd	s0,16(sp)
    80001962:	e426                	sd	s1,8(sp)
    80001964:	e04a                	sd	s2,0(sp)
    80001966:	1000                	add	s0,sp,32
    80001968:	84aa                	mv	s1,a0
    8000196a:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    8000196c:	4681                	li	a3,0
    8000196e:	4605                	li	a2,1
    80001970:	040005b7          	lui	a1,0x4000
    80001974:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001976:	05b2                	sll	a1,a1,0xc
    80001978:	ff4ff0ef          	jal	8000116c <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    8000197c:	4681                	li	a3,0
    8000197e:	4605                	li	a2,1
    80001980:	020005b7          	lui	a1,0x2000
    80001984:	15fd                	add	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001986:	05b6                	sll	a1,a1,0xd
    80001988:	8526                	mv	a0,s1
    8000198a:	fe2ff0ef          	jal	8000116c <uvmunmap>
  uvmfree(pagetable, sz);
    8000198e:	85ca                	mv	a1,s2
    80001990:	8526                	mv	a0,s1
    80001992:	a49ff0ef          	jal	800013da <uvmfree>
}
    80001996:	60e2                	ld	ra,24(sp)
    80001998:	6442                	ld	s0,16(sp)
    8000199a:	64a2                	ld	s1,8(sp)
    8000199c:	6902                	ld	s2,0(sp)
    8000199e:	6105                	add	sp,sp,32
    800019a0:	8082                	ret

00000000800019a2 <freeproc>:
{
    800019a2:	1101                	add	sp,sp,-32
    800019a4:	ec06                	sd	ra,24(sp)
    800019a6:	e822                	sd	s0,16(sp)
    800019a8:	e426                	sd	s1,8(sp)
    800019aa:	1000                	add	s0,sp,32
    800019ac:	84aa                	mv	s1,a0
  if(p->trapframe)
    800019ae:	6d28                	ld	a0,88(a0)
    800019b0:	c119                	beqz	a0,800019b6 <freeproc+0x14>
    kfree((void*)p->trapframe);
    800019b2:	83cff0ef          	jal	800009ee <kfree>
  p->trapframe = 0;
    800019b6:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    800019ba:	68a8                	ld	a0,80(s1)
    800019bc:	c501                	beqz	a0,800019c4 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    800019be:	64ac                	ld	a1,72(s1)
    800019c0:	f9dff0ef          	jal	8000195c <proc_freepagetable>
  p->pagetable = 0;
    800019c4:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    800019c8:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    800019cc:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    800019d0:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    800019d4:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    800019d8:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    800019dc:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    800019e0:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    800019e4:	0004ac23          	sw	zero,24(s1)
}
    800019e8:	60e2                	ld	ra,24(sp)
    800019ea:	6442                	ld	s0,16(sp)
    800019ec:	64a2                	ld	s1,8(sp)
    800019ee:	6105                	add	sp,sp,32
    800019f0:	8082                	ret

00000000800019f2 <allocproc>:
{
    800019f2:	1101                	add	sp,sp,-32
    800019f4:	ec06                	sd	ra,24(sp)
    800019f6:	e822                	sd	s0,16(sp)
    800019f8:	e426                	sd	s1,8(sp)
    800019fa:	e04a                	sd	s2,0(sp)
    800019fc:	1000                	add	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    800019fe:	0000e497          	auipc	s1,0xe
    80001a02:	4a248493          	add	s1,s1,1186 # 8000fea0 <proc>
    80001a06:	00014917          	auipc	s2,0x14
    80001a0a:	e9a90913          	add	s2,s2,-358 # 800158a0 <tickslock>
    acquire(&p->lock);
    80001a0e:	8526                	mv	a0,s1
    80001a10:	990ff0ef          	jal	80000ba0 <acquire>
    if(p->state == UNUSED) {
    80001a14:	4c9c                	lw	a5,24(s1)
    80001a16:	cb91                	beqz	a5,80001a2a <allocproc+0x38>
      release(&p->lock);
    80001a18:	8526                	mv	a0,s1
    80001a1a:	a1eff0ef          	jal	80000c38 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a1e:	16848493          	add	s1,s1,360
    80001a22:	ff2496e3          	bne	s1,s2,80001a0e <allocproc+0x1c>
  return 0;
    80001a26:	4481                	li	s1,0
    80001a28:	a089                	j	80001a6a <allocproc+0x78>
  p->pid = allocpid();
    80001a2a:	e71ff0ef          	jal	8000189a <allocpid>
    80001a2e:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001a30:	4785                	li	a5,1
    80001a32:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001a34:	89cff0ef          	jal	80000ad0 <kalloc>
    80001a38:	892a                	mv	s2,a0
    80001a3a:	eca8                	sd	a0,88(s1)
    80001a3c:	cd15                	beqz	a0,80001a78 <allocproc+0x86>
  p->pagetable = proc_pagetable(p);
    80001a3e:	8526                	mv	a0,s1
    80001a40:	e99ff0ef          	jal	800018d8 <proc_pagetable>
    80001a44:	892a                	mv	s2,a0
    80001a46:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001a48:	c121                	beqz	a0,80001a88 <allocproc+0x96>
  memset(&p->context, 0, sizeof(p->context));
    80001a4a:	07000613          	li	a2,112
    80001a4e:	4581                	li	a1,0
    80001a50:	06048513          	add	a0,s1,96
    80001a54:	a20ff0ef          	jal	80000c74 <memset>
  p->context.ra = (uint64)forkret;
    80001a58:	00000797          	auipc	a5,0x0
    80001a5c:	e0878793          	add	a5,a5,-504 # 80001860 <forkret>
    80001a60:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001a62:	60bc                	ld	a5,64(s1)
    80001a64:	6705                	lui	a4,0x1
    80001a66:	97ba                	add	a5,a5,a4
    80001a68:	f4bc                	sd	a5,104(s1)
}
    80001a6a:	8526                	mv	a0,s1
    80001a6c:	60e2                	ld	ra,24(sp)
    80001a6e:	6442                	ld	s0,16(sp)
    80001a70:	64a2                	ld	s1,8(sp)
    80001a72:	6902                	ld	s2,0(sp)
    80001a74:	6105                	add	sp,sp,32
    80001a76:	8082                	ret
    freeproc(p);
    80001a78:	8526                	mv	a0,s1
    80001a7a:	f29ff0ef          	jal	800019a2 <freeproc>
    release(&p->lock);
    80001a7e:	8526                	mv	a0,s1
    80001a80:	9b8ff0ef          	jal	80000c38 <release>
    return 0;
    80001a84:	84ca                	mv	s1,s2
    80001a86:	b7d5                	j	80001a6a <allocproc+0x78>
    freeproc(p);
    80001a88:	8526                	mv	a0,s1
    80001a8a:	f19ff0ef          	jal	800019a2 <freeproc>
    release(&p->lock);
    80001a8e:	8526                	mv	a0,s1
    80001a90:	9a8ff0ef          	jal	80000c38 <release>
    return 0;
    80001a94:	84ca                	mv	s1,s2
    80001a96:	bfd1                	j	80001a6a <allocproc+0x78>

0000000080001a98 <userinit>:
{
    80001a98:	1101                	add	sp,sp,-32
    80001a9a:	ec06                	sd	ra,24(sp)
    80001a9c:	e822                	sd	s0,16(sp)
    80001a9e:	e426                	sd	s1,8(sp)
    80001aa0:	1000                	add	s0,sp,32
  p = allocproc();
    80001aa2:	f51ff0ef          	jal	800019f2 <allocproc>
    80001aa6:	84aa                	mv	s1,a0
  initproc = p;
    80001aa8:	00006797          	auipc	a5,0x6
    80001aac:	e8a7b823          	sd	a0,-368(a5) # 80007938 <initproc>
  uvmfirst(p->pagetable, initcode, sizeof(initcode));
    80001ab0:	03400613          	li	a2,52
    80001ab4:	00006597          	auipc	a1,0x6
    80001ab8:	e1c58593          	add	a1,a1,-484 # 800078d0 <initcode>
    80001abc:	6928                	ld	a0,80(a0)
    80001abe:	f80ff0ef          	jal	8000123e <uvmfirst>
  p->sz = PGSIZE;
    80001ac2:	6785                	lui	a5,0x1
    80001ac4:	e4bc                	sd	a5,72(s1)
  p->trapframe->epc = 0;      // user program counter
    80001ac6:	6cb8                	ld	a4,88(s1)
    80001ac8:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE;  // user stack pointer
    80001acc:	6cb8                	ld	a4,88(s1)
    80001ace:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80001ad0:	4641                	li	a2,16
    80001ad2:	00005597          	auipc	a1,0x5
    80001ad6:	76658593          	add	a1,a1,1894 # 80007238 <digits+0x200>
    80001ada:	15848513          	add	a0,s1,344
    80001ade:	adaff0ef          	jal	80000db8 <safestrcpy>
  p->cwd = namei("/");
    80001ae2:	00005517          	auipc	a0,0x5
    80001ae6:	76650513          	add	a0,a0,1894 # 80007248 <digits+0x210>
    80001aea:	545010ef          	jal	8000382e <namei>
    80001aee:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001af2:	478d                	li	a5,3
    80001af4:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001af6:	8526                	mv	a0,s1
    80001af8:	940ff0ef          	jal	80000c38 <release>
}
    80001afc:	60e2                	ld	ra,24(sp)
    80001afe:	6442                	ld	s0,16(sp)
    80001b00:	64a2                	ld	s1,8(sp)
    80001b02:	6105                	add	sp,sp,32
    80001b04:	8082                	ret

0000000080001b06 <growproc>:
{
    80001b06:	1101                	add	sp,sp,-32
    80001b08:	ec06                	sd	ra,24(sp)
    80001b0a:	e822                	sd	s0,16(sp)
    80001b0c:	e426                	sd	s1,8(sp)
    80001b0e:	e04a                	sd	s2,0(sp)
    80001b10:	1000                	add	s0,sp,32
    80001b12:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001b14:	d1dff0ef          	jal	80001830 <myproc>
    80001b18:	84aa                	mv	s1,a0
  sz = p->sz;
    80001b1a:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001b1c:	01204c63          	bgtz	s2,80001b34 <growproc+0x2e>
  } else if(n < 0){
    80001b20:	02094463          	bltz	s2,80001b48 <growproc+0x42>
  p->sz = sz;
    80001b24:	e4ac                	sd	a1,72(s1)
  return 0;
    80001b26:	4501                	li	a0,0
}
    80001b28:	60e2                	ld	ra,24(sp)
    80001b2a:	6442                	ld	s0,16(sp)
    80001b2c:	64a2                	ld	s1,8(sp)
    80001b2e:	6902                	ld	s2,0(sp)
    80001b30:	6105                	add	sp,sp,32
    80001b32:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001b34:	4691                	li	a3,4
    80001b36:	00b90633          	add	a2,s2,a1
    80001b3a:	6928                	ld	a0,80(a0)
    80001b3c:	fa4ff0ef          	jal	800012e0 <uvmalloc>
    80001b40:	85aa                	mv	a1,a0
    80001b42:	f16d                	bnez	a0,80001b24 <growproc+0x1e>
      return -1;
    80001b44:	557d                	li	a0,-1
    80001b46:	b7cd                	j	80001b28 <growproc+0x22>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001b48:	00b90633          	add	a2,s2,a1
    80001b4c:	6928                	ld	a0,80(a0)
    80001b4e:	f4eff0ef          	jal	8000129c <uvmdealloc>
    80001b52:	85aa                	mv	a1,a0
    80001b54:	bfc1                	j	80001b24 <growproc+0x1e>

0000000080001b56 <fork>:
{
    80001b56:	7139                	add	sp,sp,-64
    80001b58:	fc06                	sd	ra,56(sp)
    80001b5a:	f822                	sd	s0,48(sp)
    80001b5c:	f426                	sd	s1,40(sp)
    80001b5e:	f04a                	sd	s2,32(sp)
    80001b60:	ec4e                	sd	s3,24(sp)
    80001b62:	e852                	sd	s4,16(sp)
    80001b64:	e456                	sd	s5,8(sp)
    80001b66:	0080                	add	s0,sp,64
  struct proc *p = myproc();
    80001b68:	cc9ff0ef          	jal	80001830 <myproc>
    80001b6c:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001b6e:	e85ff0ef          	jal	800019f2 <allocproc>
    80001b72:	0e050663          	beqz	a0,80001c5e <fork+0x108>
    80001b76:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001b78:	048ab603          	ld	a2,72(s5)
    80001b7c:	692c                	ld	a1,80(a0)
    80001b7e:	050ab503          	ld	a0,80(s5)
    80001b82:	88bff0ef          	jal	8000140c <uvmcopy>
    80001b86:	04054863          	bltz	a0,80001bd6 <fork+0x80>
  np->sz = p->sz;
    80001b8a:	048ab783          	ld	a5,72(s5)
    80001b8e:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001b92:	058ab683          	ld	a3,88(s5)
    80001b96:	87b6                	mv	a5,a3
    80001b98:	058a3703          	ld	a4,88(s4)
    80001b9c:	12068693          	add	a3,a3,288
    80001ba0:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    80001ba4:	6788                	ld	a0,8(a5)
    80001ba6:	6b8c                	ld	a1,16(a5)
    80001ba8:	6f90                	ld	a2,24(a5)
    80001baa:	01073023          	sd	a6,0(a4)
    80001bae:	e708                	sd	a0,8(a4)
    80001bb0:	eb0c                	sd	a1,16(a4)
    80001bb2:	ef10                	sd	a2,24(a4)
    80001bb4:	02078793          	add	a5,a5,32
    80001bb8:	02070713          	add	a4,a4,32
    80001bbc:	fed792e3          	bne	a5,a3,80001ba0 <fork+0x4a>
  np->trapframe->a0 = 0;
    80001bc0:	058a3783          	ld	a5,88(s4)
    80001bc4:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001bc8:	0d0a8493          	add	s1,s5,208
    80001bcc:	0d0a0913          	add	s2,s4,208
    80001bd0:	150a8993          	add	s3,s5,336
    80001bd4:	a829                	j	80001bee <fork+0x98>
    freeproc(np);
    80001bd6:	8552                	mv	a0,s4
    80001bd8:	dcbff0ef          	jal	800019a2 <freeproc>
    release(&np->lock);
    80001bdc:	8552                	mv	a0,s4
    80001bde:	85aff0ef          	jal	80000c38 <release>
    return -1;
    80001be2:	597d                	li	s2,-1
    80001be4:	a09d                	j	80001c4a <fork+0xf4>
  for(i = 0; i < NOFILE; i++)
    80001be6:	04a1                	add	s1,s1,8
    80001be8:	0921                	add	s2,s2,8
    80001bea:	01348963          	beq	s1,s3,80001bfc <fork+0xa6>
    if(p->ofile[i])
    80001bee:	6088                	ld	a0,0(s1)
    80001bf0:	d97d                	beqz	a0,80001be6 <fork+0x90>
      np->ofile[i] = filedup(p->ofile[i]);
    80001bf2:	1c6020ef          	jal	80003db8 <filedup>
    80001bf6:	00a93023          	sd	a0,0(s2)
    80001bfa:	b7f5                	j	80001be6 <fork+0x90>
  np->cwd = idup(p->cwd);
    80001bfc:	150ab503          	ld	a0,336(s5)
    80001c00:	546010ef          	jal	80003146 <idup>
    80001c04:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001c08:	4641                	li	a2,16
    80001c0a:	158a8593          	add	a1,s5,344
    80001c0e:	158a0513          	add	a0,s4,344
    80001c12:	9a6ff0ef          	jal	80000db8 <safestrcpy>
  pid = np->pid;
    80001c16:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001c1a:	8552                	mv	a0,s4
    80001c1c:	81cff0ef          	jal	80000c38 <release>
  acquire(&wait_lock);
    80001c20:	0000e497          	auipc	s1,0xe
    80001c24:	e6848493          	add	s1,s1,-408 # 8000fa88 <wait_lock>
    80001c28:	8526                	mv	a0,s1
    80001c2a:	f77fe0ef          	jal	80000ba0 <acquire>
  np->parent = p;
    80001c2e:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001c32:	8526                	mv	a0,s1
    80001c34:	804ff0ef          	jal	80000c38 <release>
  acquire(&np->lock);
    80001c38:	8552                	mv	a0,s4
    80001c3a:	f67fe0ef          	jal	80000ba0 <acquire>
  np->state = RUNNABLE;
    80001c3e:	478d                	li	a5,3
    80001c40:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001c44:	8552                	mv	a0,s4
    80001c46:	ff3fe0ef          	jal	80000c38 <release>
}
    80001c4a:	854a                	mv	a0,s2
    80001c4c:	70e2                	ld	ra,56(sp)
    80001c4e:	7442                	ld	s0,48(sp)
    80001c50:	74a2                	ld	s1,40(sp)
    80001c52:	7902                	ld	s2,32(sp)
    80001c54:	69e2                	ld	s3,24(sp)
    80001c56:	6a42                	ld	s4,16(sp)
    80001c58:	6aa2                	ld	s5,8(sp)
    80001c5a:	6121                	add	sp,sp,64
    80001c5c:	8082                	ret
    return -1;
    80001c5e:	597d                	li	s2,-1
    80001c60:	b7ed                	j	80001c4a <fork+0xf4>

0000000080001c62 <scheduler>:
{
    80001c62:	715d                	add	sp,sp,-80
    80001c64:	e486                	sd	ra,72(sp)
    80001c66:	e0a2                	sd	s0,64(sp)
    80001c68:	fc26                	sd	s1,56(sp)
    80001c6a:	f84a                	sd	s2,48(sp)
    80001c6c:	f44e                	sd	s3,40(sp)
    80001c6e:	f052                	sd	s4,32(sp)
    80001c70:	ec56                	sd	s5,24(sp)
    80001c72:	e85a                	sd	s6,16(sp)
    80001c74:	e45e                	sd	s7,8(sp)
    80001c76:	e062                	sd	s8,0(sp)
    80001c78:	0880                	add	s0,sp,80
    80001c7a:	8792                	mv	a5,tp
  int id = r_tp();
    80001c7c:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001c7e:	00779b13          	sll	s6,a5,0x7
    80001c82:	0000e717          	auipc	a4,0xe
    80001c86:	dee70713          	add	a4,a4,-530 # 8000fa70 <pid_lock>
    80001c8a:	975a                	add	a4,a4,s6
    80001c8c:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001c90:	0000e717          	auipc	a4,0xe
    80001c94:	e1870713          	add	a4,a4,-488 # 8000faa8 <cpus+0x8>
    80001c98:	9b3a                	add	s6,s6,a4
        p->state = RUNNING;
    80001c9a:	4c11                	li	s8,4
        c->proc = p;
    80001c9c:	079e                	sll	a5,a5,0x7
    80001c9e:	0000ea17          	auipc	s4,0xe
    80001ca2:	dd2a0a13          	add	s4,s4,-558 # 8000fa70 <pid_lock>
    80001ca6:	9a3e                	add	s4,s4,a5
        found = 1;
    80001ca8:	4b85                	li	s7,1
    for(p = proc; p < &proc[NPROC]; p++) {
    80001caa:	00014997          	auipc	s3,0x14
    80001cae:	bf698993          	add	s3,s3,-1034 # 800158a0 <tickslock>
    80001cb2:	a0a9                	j	80001cfc <scheduler+0x9a>
      release(&p->lock);
    80001cb4:	8526                	mv	a0,s1
    80001cb6:	f83fe0ef          	jal	80000c38 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001cba:	16848493          	add	s1,s1,360
    80001cbe:	03348563          	beq	s1,s3,80001ce8 <scheduler+0x86>
      acquire(&p->lock);
    80001cc2:	8526                	mv	a0,s1
    80001cc4:	eddfe0ef          	jal	80000ba0 <acquire>
      if(p->state == RUNNABLE) {
    80001cc8:	4c9c                	lw	a5,24(s1)
    80001cca:	ff2795e3          	bne	a5,s2,80001cb4 <scheduler+0x52>
        p->state = RUNNING;
    80001cce:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001cd2:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001cd6:	06048593          	add	a1,s1,96
    80001cda:	855a                	mv	a0,s6
    80001cdc:	5b4000ef          	jal	80002290 <swtch>
        c->proc = 0;
    80001ce0:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001ce4:	8ade                	mv	s5,s7
    80001ce6:	b7f9                	j	80001cb4 <scheduler+0x52>
    if(found == 0) {
    80001ce8:	000a9a63          	bnez	s5,80001cfc <scheduler+0x9a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001cec:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001cf0:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001cf4:	10079073          	csrw	sstatus,a5
      asm volatile("wfi");
    80001cf8:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001cfc:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001d00:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001d04:	10079073          	csrw	sstatus,a5
    int found = 0;
    80001d08:	4a81                	li	s5,0
    for(p = proc; p < &proc[NPROC]; p++) {
    80001d0a:	0000e497          	auipc	s1,0xe
    80001d0e:	19648493          	add	s1,s1,406 # 8000fea0 <proc>
      if(p->state == RUNNABLE) {
    80001d12:	490d                	li	s2,3
    80001d14:	b77d                	j	80001cc2 <scheduler+0x60>

0000000080001d16 <sched>:
{
    80001d16:	7179                	add	sp,sp,-48
    80001d18:	f406                	sd	ra,40(sp)
    80001d1a:	f022                	sd	s0,32(sp)
    80001d1c:	ec26                	sd	s1,24(sp)
    80001d1e:	e84a                	sd	s2,16(sp)
    80001d20:	e44e                	sd	s3,8(sp)
    80001d22:	1800                	add	s0,sp,48
  struct proc *p = myproc();
    80001d24:	b0dff0ef          	jal	80001830 <myproc>
    80001d28:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001d2a:	e0dfe0ef          	jal	80000b36 <holding>
    80001d2e:	c92d                	beqz	a0,80001da0 <sched+0x8a>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001d30:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80001d32:	2781                	sext.w	a5,a5
    80001d34:	079e                	sll	a5,a5,0x7
    80001d36:	0000e717          	auipc	a4,0xe
    80001d3a:	d3a70713          	add	a4,a4,-710 # 8000fa70 <pid_lock>
    80001d3e:	97ba                	add	a5,a5,a4
    80001d40:	0a87a703          	lw	a4,168(a5)
    80001d44:	4785                	li	a5,1
    80001d46:	06f71363          	bne	a4,a5,80001dac <sched+0x96>
  if(p->state == RUNNING)
    80001d4a:	4c98                	lw	a4,24(s1)
    80001d4c:	4791                	li	a5,4
    80001d4e:	06f70563          	beq	a4,a5,80001db8 <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001d52:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001d56:	8b89                	and	a5,a5,2
  if(intr_get())
    80001d58:	e7b5                	bnez	a5,80001dc4 <sched+0xae>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001d5a:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001d5c:	0000e917          	auipc	s2,0xe
    80001d60:	d1490913          	add	s2,s2,-748 # 8000fa70 <pid_lock>
    80001d64:	2781                	sext.w	a5,a5
    80001d66:	079e                	sll	a5,a5,0x7
    80001d68:	97ca                	add	a5,a5,s2
    80001d6a:	0ac7a983          	lw	s3,172(a5)
    80001d6e:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001d70:	2781                	sext.w	a5,a5
    80001d72:	079e                	sll	a5,a5,0x7
    80001d74:	0000e597          	auipc	a1,0xe
    80001d78:	d3458593          	add	a1,a1,-716 # 8000faa8 <cpus+0x8>
    80001d7c:	95be                	add	a1,a1,a5
    80001d7e:	06048513          	add	a0,s1,96
    80001d82:	50e000ef          	jal	80002290 <swtch>
    80001d86:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001d88:	2781                	sext.w	a5,a5
    80001d8a:	079e                	sll	a5,a5,0x7
    80001d8c:	993e                	add	s2,s2,a5
    80001d8e:	0b392623          	sw	s3,172(s2)
}
    80001d92:	70a2                	ld	ra,40(sp)
    80001d94:	7402                	ld	s0,32(sp)
    80001d96:	64e2                	ld	s1,24(sp)
    80001d98:	6942                	ld	s2,16(sp)
    80001d9a:	69a2                	ld	s3,8(sp)
    80001d9c:	6145                	add	sp,sp,48
    80001d9e:	8082                	ret
    panic("sched p->lock");
    80001da0:	00005517          	auipc	a0,0x5
    80001da4:	4b050513          	add	a0,a0,1200 # 80007250 <digits+0x218>
    80001da8:	9b7fe0ef          	jal	8000075e <panic>
    panic("sched locks");
    80001dac:	00005517          	auipc	a0,0x5
    80001db0:	4b450513          	add	a0,a0,1204 # 80007260 <digits+0x228>
    80001db4:	9abfe0ef          	jal	8000075e <panic>
    panic("sched running");
    80001db8:	00005517          	auipc	a0,0x5
    80001dbc:	4b850513          	add	a0,a0,1208 # 80007270 <digits+0x238>
    80001dc0:	99ffe0ef          	jal	8000075e <panic>
    panic("sched interruptible");
    80001dc4:	00005517          	auipc	a0,0x5
    80001dc8:	4bc50513          	add	a0,a0,1212 # 80007280 <digits+0x248>
    80001dcc:	993fe0ef          	jal	8000075e <panic>

0000000080001dd0 <yield>:
{
    80001dd0:	1101                	add	sp,sp,-32
    80001dd2:	ec06                	sd	ra,24(sp)
    80001dd4:	e822                	sd	s0,16(sp)
    80001dd6:	e426                	sd	s1,8(sp)
    80001dd8:	1000                	add	s0,sp,32
  struct proc *p = myproc();
    80001dda:	a57ff0ef          	jal	80001830 <myproc>
    80001dde:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001de0:	dc1fe0ef          	jal	80000ba0 <acquire>
  p->state = RUNNABLE;
    80001de4:	478d                	li	a5,3
    80001de6:	cc9c                	sw	a5,24(s1)
  sched();
    80001de8:	f2fff0ef          	jal	80001d16 <sched>
  release(&p->lock);
    80001dec:	8526                	mv	a0,s1
    80001dee:	e4bfe0ef          	jal	80000c38 <release>
}
    80001df2:	60e2                	ld	ra,24(sp)
    80001df4:	6442                	ld	s0,16(sp)
    80001df6:	64a2                	ld	s1,8(sp)
    80001df8:	6105                	add	sp,sp,32
    80001dfa:	8082                	ret

0000000080001dfc <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80001dfc:	7179                	add	sp,sp,-48
    80001dfe:	f406                	sd	ra,40(sp)
    80001e00:	f022                	sd	s0,32(sp)
    80001e02:	ec26                	sd	s1,24(sp)
    80001e04:	e84a                	sd	s2,16(sp)
    80001e06:	e44e                	sd	s3,8(sp)
    80001e08:	1800                	add	s0,sp,48
    80001e0a:	89aa                	mv	s3,a0
    80001e0c:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80001e0e:	a23ff0ef          	jal	80001830 <myproc>
    80001e12:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80001e14:	d8dfe0ef          	jal	80000ba0 <acquire>
  release(lk);
    80001e18:	854a                	mv	a0,s2
    80001e1a:	e1ffe0ef          	jal	80000c38 <release>

  // Go to sleep.
  p->chan = chan;
    80001e1e:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80001e22:	4789                	li	a5,2
    80001e24:	cc9c                	sw	a5,24(s1)

  sched();
    80001e26:	ef1ff0ef          	jal	80001d16 <sched>

  // Tidy up.
  p->chan = 0;
    80001e2a:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80001e2e:	8526                	mv	a0,s1
    80001e30:	e09fe0ef          	jal	80000c38 <release>
  acquire(lk);
    80001e34:	854a                	mv	a0,s2
    80001e36:	d6bfe0ef          	jal	80000ba0 <acquire>
}
    80001e3a:	70a2                	ld	ra,40(sp)
    80001e3c:	7402                	ld	s0,32(sp)
    80001e3e:	64e2                	ld	s1,24(sp)
    80001e40:	6942                	ld	s2,16(sp)
    80001e42:	69a2                	ld	s3,8(sp)
    80001e44:	6145                	add	sp,sp,48
    80001e46:	8082                	ret

0000000080001e48 <wakeup>:

// Wake up all processes sleeping on chan.
// Must be called without any p->lock.
void
wakeup(void *chan)
{
    80001e48:	7139                	add	sp,sp,-64
    80001e4a:	fc06                	sd	ra,56(sp)
    80001e4c:	f822                	sd	s0,48(sp)
    80001e4e:	f426                	sd	s1,40(sp)
    80001e50:	f04a                	sd	s2,32(sp)
    80001e52:	ec4e                	sd	s3,24(sp)
    80001e54:	e852                	sd	s4,16(sp)
    80001e56:	e456                	sd	s5,8(sp)
    80001e58:	0080                	add	s0,sp,64
    80001e5a:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    80001e5c:	0000e497          	auipc	s1,0xe
    80001e60:	04448493          	add	s1,s1,68 # 8000fea0 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80001e64:	4989                	li	s3,2
        p->state = RUNNABLE;
    80001e66:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80001e68:	00014917          	auipc	s2,0x14
    80001e6c:	a3890913          	add	s2,s2,-1480 # 800158a0 <tickslock>
    80001e70:	a801                	j	80001e80 <wakeup+0x38>
      }
      release(&p->lock);
    80001e72:	8526                	mv	a0,s1
    80001e74:	dc5fe0ef          	jal	80000c38 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001e78:	16848493          	add	s1,s1,360
    80001e7c:	03248263          	beq	s1,s2,80001ea0 <wakeup+0x58>
    if(p != myproc()){
    80001e80:	9b1ff0ef          	jal	80001830 <myproc>
    80001e84:	fea48ae3          	beq	s1,a0,80001e78 <wakeup+0x30>
      acquire(&p->lock);
    80001e88:	8526                	mv	a0,s1
    80001e8a:	d17fe0ef          	jal	80000ba0 <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80001e8e:	4c9c                	lw	a5,24(s1)
    80001e90:	ff3791e3          	bne	a5,s3,80001e72 <wakeup+0x2a>
    80001e94:	709c                	ld	a5,32(s1)
    80001e96:	fd479ee3          	bne	a5,s4,80001e72 <wakeup+0x2a>
        p->state = RUNNABLE;
    80001e9a:	0154ac23          	sw	s5,24(s1)
    80001e9e:	bfd1                	j	80001e72 <wakeup+0x2a>
    }
  }
}
    80001ea0:	70e2                	ld	ra,56(sp)
    80001ea2:	7442                	ld	s0,48(sp)
    80001ea4:	74a2                	ld	s1,40(sp)
    80001ea6:	7902                	ld	s2,32(sp)
    80001ea8:	69e2                	ld	s3,24(sp)
    80001eaa:	6a42                	ld	s4,16(sp)
    80001eac:	6aa2                	ld	s5,8(sp)
    80001eae:	6121                	add	sp,sp,64
    80001eb0:	8082                	ret

0000000080001eb2 <reparent>:
{
    80001eb2:	7179                	add	sp,sp,-48
    80001eb4:	f406                	sd	ra,40(sp)
    80001eb6:	f022                	sd	s0,32(sp)
    80001eb8:	ec26                	sd	s1,24(sp)
    80001eba:	e84a                	sd	s2,16(sp)
    80001ebc:	e44e                	sd	s3,8(sp)
    80001ebe:	e052                	sd	s4,0(sp)
    80001ec0:	1800                	add	s0,sp,48
    80001ec2:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001ec4:	0000e497          	auipc	s1,0xe
    80001ec8:	fdc48493          	add	s1,s1,-36 # 8000fea0 <proc>
      pp->parent = initproc;
    80001ecc:	00006a17          	auipc	s4,0x6
    80001ed0:	a6ca0a13          	add	s4,s4,-1428 # 80007938 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001ed4:	00014997          	auipc	s3,0x14
    80001ed8:	9cc98993          	add	s3,s3,-1588 # 800158a0 <tickslock>
    80001edc:	a029                	j	80001ee6 <reparent+0x34>
    80001ede:	16848493          	add	s1,s1,360
    80001ee2:	01348b63          	beq	s1,s3,80001ef8 <reparent+0x46>
    if(pp->parent == p){
    80001ee6:	7c9c                	ld	a5,56(s1)
    80001ee8:	ff279be3          	bne	a5,s2,80001ede <reparent+0x2c>
      pp->parent = initproc;
    80001eec:	000a3503          	ld	a0,0(s4)
    80001ef0:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80001ef2:	f57ff0ef          	jal	80001e48 <wakeup>
    80001ef6:	b7e5                	j	80001ede <reparent+0x2c>
}
    80001ef8:	70a2                	ld	ra,40(sp)
    80001efa:	7402                	ld	s0,32(sp)
    80001efc:	64e2                	ld	s1,24(sp)
    80001efe:	6942                	ld	s2,16(sp)
    80001f00:	69a2                	ld	s3,8(sp)
    80001f02:	6a02                	ld	s4,0(sp)
    80001f04:	6145                	add	sp,sp,48
    80001f06:	8082                	ret

0000000080001f08 <exit>:
{
    80001f08:	7179                	add	sp,sp,-48
    80001f0a:	f406                	sd	ra,40(sp)
    80001f0c:	f022                	sd	s0,32(sp)
    80001f0e:	ec26                	sd	s1,24(sp)
    80001f10:	e84a                	sd	s2,16(sp)
    80001f12:	e44e                	sd	s3,8(sp)
    80001f14:	e052                	sd	s4,0(sp)
    80001f16:	1800                	add	s0,sp,48
    80001f18:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80001f1a:	917ff0ef          	jal	80001830 <myproc>
    80001f1e:	89aa                	mv	s3,a0
  if(p == initproc)
    80001f20:	00006797          	auipc	a5,0x6
    80001f24:	a187b783          	ld	a5,-1512(a5) # 80007938 <initproc>
    80001f28:	0d050493          	add	s1,a0,208
    80001f2c:	15050913          	add	s2,a0,336
    80001f30:	00a79f63          	bne	a5,a0,80001f4e <exit+0x46>
    panic("init exiting");
    80001f34:	00005517          	auipc	a0,0x5
    80001f38:	36450513          	add	a0,a0,868 # 80007298 <digits+0x260>
    80001f3c:	823fe0ef          	jal	8000075e <panic>
      fileclose(f);
    80001f40:	6bf010ef          	jal	80003dfe <fileclose>
      p->ofile[fd] = 0;
    80001f44:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80001f48:	04a1                	add	s1,s1,8
    80001f4a:	01248563          	beq	s1,s2,80001f54 <exit+0x4c>
    if(p->ofile[fd]){
    80001f4e:	6088                	ld	a0,0(s1)
    80001f50:	f965                	bnez	a0,80001f40 <exit+0x38>
    80001f52:	bfdd                	j	80001f48 <exit+0x40>
  begin_op();
    80001f54:	297010ef          	jal	800039ea <begin_op>
  iput(p->cwd);
    80001f58:	1509b503          	ld	a0,336(s3)
    80001f5c:	39e010ef          	jal	800032fa <iput>
  end_op();
    80001f60:	2f5010ef          	jal	80003a54 <end_op>
  p->cwd = 0;
    80001f64:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80001f68:	0000e497          	auipc	s1,0xe
    80001f6c:	b2048493          	add	s1,s1,-1248 # 8000fa88 <wait_lock>
    80001f70:	8526                	mv	a0,s1
    80001f72:	c2ffe0ef          	jal	80000ba0 <acquire>
  reparent(p);
    80001f76:	854e                	mv	a0,s3
    80001f78:	f3bff0ef          	jal	80001eb2 <reparent>
  wakeup(p->parent);
    80001f7c:	0389b503          	ld	a0,56(s3)
    80001f80:	ec9ff0ef          	jal	80001e48 <wakeup>
  acquire(&p->lock);
    80001f84:	854e                	mv	a0,s3
    80001f86:	c1bfe0ef          	jal	80000ba0 <acquire>
  p->xstate = status;
    80001f8a:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    80001f8e:	4795                	li	a5,5
    80001f90:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80001f94:	8526                	mv	a0,s1
    80001f96:	ca3fe0ef          	jal	80000c38 <release>
  sched();
    80001f9a:	d7dff0ef          	jal	80001d16 <sched>
  panic("zombie exit");
    80001f9e:	00005517          	auipc	a0,0x5
    80001fa2:	30a50513          	add	a0,a0,778 # 800072a8 <digits+0x270>
    80001fa6:	fb8fe0ef          	jal	8000075e <panic>

0000000080001faa <kill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kill(int pid)
{
    80001faa:	7179                	add	sp,sp,-48
    80001fac:	f406                	sd	ra,40(sp)
    80001fae:	f022                	sd	s0,32(sp)
    80001fb0:	ec26                	sd	s1,24(sp)
    80001fb2:	e84a                	sd	s2,16(sp)
    80001fb4:	e44e                	sd	s3,8(sp)
    80001fb6:	1800                	add	s0,sp,48
    80001fb8:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    80001fba:	0000e497          	auipc	s1,0xe
    80001fbe:	ee648493          	add	s1,s1,-282 # 8000fea0 <proc>
    80001fc2:	00014997          	auipc	s3,0x14
    80001fc6:	8de98993          	add	s3,s3,-1826 # 800158a0 <tickslock>
    acquire(&p->lock);
    80001fca:	8526                	mv	a0,s1
    80001fcc:	bd5fe0ef          	jal	80000ba0 <acquire>
    if(p->pid == pid){
    80001fd0:	589c                	lw	a5,48(s1)
    80001fd2:	01278b63          	beq	a5,s2,80001fe8 <kill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80001fd6:	8526                	mv	a0,s1
    80001fd8:	c61fe0ef          	jal	80000c38 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80001fdc:	16848493          	add	s1,s1,360
    80001fe0:	ff3495e3          	bne	s1,s3,80001fca <kill+0x20>
  }
  return -1;
    80001fe4:	557d                	li	a0,-1
    80001fe6:	a819                	j	80001ffc <kill+0x52>
      p->killed = 1;
    80001fe8:	4785                	li	a5,1
    80001fea:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    80001fec:	4c98                	lw	a4,24(s1)
    80001fee:	4789                	li	a5,2
    80001ff0:	00f70d63          	beq	a4,a5,8000200a <kill+0x60>
      release(&p->lock);
    80001ff4:	8526                	mv	a0,s1
    80001ff6:	c43fe0ef          	jal	80000c38 <release>
      return 0;
    80001ffa:	4501                	li	a0,0
}
    80001ffc:	70a2                	ld	ra,40(sp)
    80001ffe:	7402                	ld	s0,32(sp)
    80002000:	64e2                	ld	s1,24(sp)
    80002002:	6942                	ld	s2,16(sp)
    80002004:	69a2                	ld	s3,8(sp)
    80002006:	6145                	add	sp,sp,48
    80002008:	8082                	ret
        p->state = RUNNABLE;
    8000200a:	478d                	li	a5,3
    8000200c:	cc9c                	sw	a5,24(s1)
    8000200e:	b7dd                	j	80001ff4 <kill+0x4a>

0000000080002010 <setkilled>:

void
setkilled(struct proc *p)
{
    80002010:	1101                	add	sp,sp,-32
    80002012:	ec06                	sd	ra,24(sp)
    80002014:	e822                	sd	s0,16(sp)
    80002016:	e426                	sd	s1,8(sp)
    80002018:	1000                	add	s0,sp,32
    8000201a:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000201c:	b85fe0ef          	jal	80000ba0 <acquire>
  p->killed = 1;
    80002020:	4785                	li	a5,1
    80002022:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    80002024:	8526                	mv	a0,s1
    80002026:	c13fe0ef          	jal	80000c38 <release>
}
    8000202a:	60e2                	ld	ra,24(sp)
    8000202c:	6442                	ld	s0,16(sp)
    8000202e:	64a2                	ld	s1,8(sp)
    80002030:	6105                	add	sp,sp,32
    80002032:	8082                	ret

0000000080002034 <killed>:

int
killed(struct proc *p)
{
    80002034:	1101                	add	sp,sp,-32
    80002036:	ec06                	sd	ra,24(sp)
    80002038:	e822                	sd	s0,16(sp)
    8000203a:	e426                	sd	s1,8(sp)
    8000203c:	e04a                	sd	s2,0(sp)
    8000203e:	1000                	add	s0,sp,32
    80002040:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    80002042:	b5ffe0ef          	jal	80000ba0 <acquire>
  k = p->killed;
    80002046:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    8000204a:	8526                	mv	a0,s1
    8000204c:	bedfe0ef          	jal	80000c38 <release>
  return k;
}
    80002050:	854a                	mv	a0,s2
    80002052:	60e2                	ld	ra,24(sp)
    80002054:	6442                	ld	s0,16(sp)
    80002056:	64a2                	ld	s1,8(sp)
    80002058:	6902                	ld	s2,0(sp)
    8000205a:	6105                	add	sp,sp,32
    8000205c:	8082                	ret

000000008000205e <wait>:
{
    8000205e:	715d                	add	sp,sp,-80
    80002060:	e486                	sd	ra,72(sp)
    80002062:	e0a2                	sd	s0,64(sp)
    80002064:	fc26                	sd	s1,56(sp)
    80002066:	f84a                	sd	s2,48(sp)
    80002068:	f44e                	sd	s3,40(sp)
    8000206a:	f052                	sd	s4,32(sp)
    8000206c:	ec56                	sd	s5,24(sp)
    8000206e:	e85a                	sd	s6,16(sp)
    80002070:	e45e                	sd	s7,8(sp)
    80002072:	e062                	sd	s8,0(sp)
    80002074:	0880                	add	s0,sp,80
    80002076:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    80002078:	fb8ff0ef          	jal	80001830 <myproc>
    8000207c:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000207e:	0000e517          	auipc	a0,0xe
    80002082:	a0a50513          	add	a0,a0,-1526 # 8000fa88 <wait_lock>
    80002086:	b1bfe0ef          	jal	80000ba0 <acquire>
    havekids = 0;
    8000208a:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    8000208c:	4a15                	li	s4,5
        havekids = 1;
    8000208e:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002090:	00014997          	auipc	s3,0x14
    80002094:	81098993          	add	s3,s3,-2032 # 800158a0 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002098:	0000ec17          	auipc	s8,0xe
    8000209c:	9f0c0c13          	add	s8,s8,-1552 # 8000fa88 <wait_lock>
    800020a0:	a871                	j	8000213c <wait+0xde>
          pid = pp->pid;
    800020a2:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    800020a6:	000b0c63          	beqz	s6,800020be <wait+0x60>
    800020aa:	4691                	li	a3,4
    800020ac:	02c48613          	add	a2,s1,44
    800020b0:	85da                	mv	a1,s6
    800020b2:	05093503          	ld	a0,80(s2)
    800020b6:	c32ff0ef          	jal	800014e8 <copyout>
    800020ba:	02054b63          	bltz	a0,800020f0 <wait+0x92>
          freeproc(pp);
    800020be:	8526                	mv	a0,s1
    800020c0:	8e3ff0ef          	jal	800019a2 <freeproc>
          release(&pp->lock);
    800020c4:	8526                	mv	a0,s1
    800020c6:	b73fe0ef          	jal	80000c38 <release>
          release(&wait_lock);
    800020ca:	0000e517          	auipc	a0,0xe
    800020ce:	9be50513          	add	a0,a0,-1602 # 8000fa88 <wait_lock>
    800020d2:	b67fe0ef          	jal	80000c38 <release>
}
    800020d6:	854e                	mv	a0,s3
    800020d8:	60a6                	ld	ra,72(sp)
    800020da:	6406                	ld	s0,64(sp)
    800020dc:	74e2                	ld	s1,56(sp)
    800020de:	7942                	ld	s2,48(sp)
    800020e0:	79a2                	ld	s3,40(sp)
    800020e2:	7a02                	ld	s4,32(sp)
    800020e4:	6ae2                	ld	s5,24(sp)
    800020e6:	6b42                	ld	s6,16(sp)
    800020e8:	6ba2                	ld	s7,8(sp)
    800020ea:	6c02                	ld	s8,0(sp)
    800020ec:	6161                	add	sp,sp,80
    800020ee:	8082                	ret
            release(&pp->lock);
    800020f0:	8526                	mv	a0,s1
    800020f2:	b47fe0ef          	jal	80000c38 <release>
            release(&wait_lock);
    800020f6:	0000e517          	auipc	a0,0xe
    800020fa:	99250513          	add	a0,a0,-1646 # 8000fa88 <wait_lock>
    800020fe:	b3bfe0ef          	jal	80000c38 <release>
            return -1;
    80002102:	59fd                	li	s3,-1
    80002104:	bfc9                	j	800020d6 <wait+0x78>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002106:	16848493          	add	s1,s1,360
    8000210a:	03348063          	beq	s1,s3,8000212a <wait+0xcc>
      if(pp->parent == p){
    8000210e:	7c9c                	ld	a5,56(s1)
    80002110:	ff279be3          	bne	a5,s2,80002106 <wait+0xa8>
        acquire(&pp->lock);
    80002114:	8526                	mv	a0,s1
    80002116:	a8bfe0ef          	jal	80000ba0 <acquire>
        if(pp->state == ZOMBIE){
    8000211a:	4c9c                	lw	a5,24(s1)
    8000211c:	f94783e3          	beq	a5,s4,800020a2 <wait+0x44>
        release(&pp->lock);
    80002120:	8526                	mv	a0,s1
    80002122:	b17fe0ef          	jal	80000c38 <release>
        havekids = 1;
    80002126:	8756                	mv	a4,s5
    80002128:	bff9                	j	80002106 <wait+0xa8>
    if(!havekids || killed(p)){
    8000212a:	cf19                	beqz	a4,80002148 <wait+0xea>
    8000212c:	854a                	mv	a0,s2
    8000212e:	f07ff0ef          	jal	80002034 <killed>
    80002132:	e919                	bnez	a0,80002148 <wait+0xea>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002134:	85e2                	mv	a1,s8
    80002136:	854a                	mv	a0,s2
    80002138:	cc5ff0ef          	jal	80001dfc <sleep>
    havekids = 0;
    8000213c:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000213e:	0000e497          	auipc	s1,0xe
    80002142:	d6248493          	add	s1,s1,-670 # 8000fea0 <proc>
    80002146:	b7e1                	j	8000210e <wait+0xb0>
      release(&wait_lock);
    80002148:	0000e517          	auipc	a0,0xe
    8000214c:	94050513          	add	a0,a0,-1728 # 8000fa88 <wait_lock>
    80002150:	ae9fe0ef          	jal	80000c38 <release>
      return -1;
    80002154:	59fd                	li	s3,-1
    80002156:	b741                	j	800020d6 <wait+0x78>

0000000080002158 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002158:	7179                	add	sp,sp,-48
    8000215a:	f406                	sd	ra,40(sp)
    8000215c:	f022                	sd	s0,32(sp)
    8000215e:	ec26                	sd	s1,24(sp)
    80002160:	e84a                	sd	s2,16(sp)
    80002162:	e44e                	sd	s3,8(sp)
    80002164:	e052                	sd	s4,0(sp)
    80002166:	1800                	add	s0,sp,48
    80002168:	84aa                	mv	s1,a0
    8000216a:	892e                	mv	s2,a1
    8000216c:	89b2                	mv	s3,a2
    8000216e:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002170:	ec0ff0ef          	jal	80001830 <myproc>
  if(user_dst){
    80002174:	cc99                	beqz	s1,80002192 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    80002176:	86d2                	mv	a3,s4
    80002178:	864e                	mv	a2,s3
    8000217a:	85ca                	mv	a1,s2
    8000217c:	6928                	ld	a0,80(a0)
    8000217e:	b6aff0ef          	jal	800014e8 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002182:	70a2                	ld	ra,40(sp)
    80002184:	7402                	ld	s0,32(sp)
    80002186:	64e2                	ld	s1,24(sp)
    80002188:	6942                	ld	s2,16(sp)
    8000218a:	69a2                	ld	s3,8(sp)
    8000218c:	6a02                	ld	s4,0(sp)
    8000218e:	6145                	add	sp,sp,48
    80002190:	8082                	ret
    memmove((char *)dst, src, len);
    80002192:	000a061b          	sext.w	a2,s4
    80002196:	85ce                	mv	a1,s3
    80002198:	854a                	mv	a0,s2
    8000219a:	b37fe0ef          	jal	80000cd0 <memmove>
    return 0;
    8000219e:	8526                	mv	a0,s1
    800021a0:	b7cd                	j	80002182 <either_copyout+0x2a>

00000000800021a2 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800021a2:	7179                	add	sp,sp,-48
    800021a4:	f406                	sd	ra,40(sp)
    800021a6:	f022                	sd	s0,32(sp)
    800021a8:	ec26                	sd	s1,24(sp)
    800021aa:	e84a                	sd	s2,16(sp)
    800021ac:	e44e                	sd	s3,8(sp)
    800021ae:	e052                	sd	s4,0(sp)
    800021b0:	1800                	add	s0,sp,48
    800021b2:	892a                	mv	s2,a0
    800021b4:	84ae                	mv	s1,a1
    800021b6:	89b2                	mv	s3,a2
    800021b8:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800021ba:	e76ff0ef          	jal	80001830 <myproc>
  if(user_src){
    800021be:	cc99                	beqz	s1,800021dc <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    800021c0:	86d2                	mv	a3,s4
    800021c2:	864e                	mv	a2,s3
    800021c4:	85ca                	mv	a1,s2
    800021c6:	6928                	ld	a0,80(a0)
    800021c8:	bd8ff0ef          	jal	800015a0 <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    800021cc:	70a2                	ld	ra,40(sp)
    800021ce:	7402                	ld	s0,32(sp)
    800021d0:	64e2                	ld	s1,24(sp)
    800021d2:	6942                	ld	s2,16(sp)
    800021d4:	69a2                	ld	s3,8(sp)
    800021d6:	6a02                	ld	s4,0(sp)
    800021d8:	6145                	add	sp,sp,48
    800021da:	8082                	ret
    memmove(dst, (char*)src, len);
    800021dc:	000a061b          	sext.w	a2,s4
    800021e0:	85ce                	mv	a1,s3
    800021e2:	854a                	mv	a0,s2
    800021e4:	aedfe0ef          	jal	80000cd0 <memmove>
    return 0;
    800021e8:	8526                	mv	a0,s1
    800021ea:	b7cd                	j	800021cc <either_copyin+0x2a>

00000000800021ec <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800021ec:	715d                	add	sp,sp,-80
    800021ee:	e486                	sd	ra,72(sp)
    800021f0:	e0a2                	sd	s0,64(sp)
    800021f2:	fc26                	sd	s1,56(sp)
    800021f4:	f84a                	sd	s2,48(sp)
    800021f6:	f44e                	sd	s3,40(sp)
    800021f8:	f052                	sd	s4,32(sp)
    800021fa:	ec56                	sd	s5,24(sp)
    800021fc:	e85a                	sd	s6,16(sp)
    800021fe:	e45e                	sd	s7,8(sp)
    80002200:	0880                	add	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002202:	00005517          	auipc	a0,0x5
    80002206:	ebe50513          	add	a0,a0,-322 # 800070c0 <digits+0x88>
    8000220a:	a94fe0ef          	jal	8000049e <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    8000220e:	0000e497          	auipc	s1,0xe
    80002212:	dea48493          	add	s1,s1,-534 # 8000fff8 <proc+0x158>
    80002216:	00013917          	auipc	s2,0x13
    8000221a:	7e290913          	add	s2,s2,2018 # 800159f8 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000221e:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002220:	00005997          	auipc	s3,0x5
    80002224:	09898993          	add	s3,s3,152 # 800072b8 <digits+0x280>
    printf("%d %s %s", p->pid, state, p->name);
    80002228:	00005a97          	auipc	s5,0x5
    8000222c:	098a8a93          	add	s5,s5,152 # 800072c0 <digits+0x288>
    printf("\n");
    80002230:	00005a17          	auipc	s4,0x5
    80002234:	e90a0a13          	add	s4,s4,-368 # 800070c0 <digits+0x88>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002238:	00005b97          	auipc	s7,0x5
    8000223c:	0c8b8b93          	add	s7,s7,200 # 80007300 <states.0>
    80002240:	a829                	j	8000225a <procdump+0x6e>
    printf("%d %s %s", p->pid, state, p->name);
    80002242:	ed86a583          	lw	a1,-296(a3)
    80002246:	8556                	mv	a0,s5
    80002248:	a56fe0ef          	jal	8000049e <printf>
    printf("\n");
    8000224c:	8552                	mv	a0,s4
    8000224e:	a50fe0ef          	jal	8000049e <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002252:	16848493          	add	s1,s1,360
    80002256:	03248263          	beq	s1,s2,8000227a <procdump+0x8e>
    if(p->state == UNUSED)
    8000225a:	86a6                	mv	a3,s1
    8000225c:	ec04a783          	lw	a5,-320(s1)
    80002260:	dbed                	beqz	a5,80002252 <procdump+0x66>
      state = "???";
    80002262:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002264:	fcfb6fe3          	bltu	s6,a5,80002242 <procdump+0x56>
    80002268:	02079713          	sll	a4,a5,0x20
    8000226c:	01d75793          	srl	a5,a4,0x1d
    80002270:	97de                	add	a5,a5,s7
    80002272:	6390                	ld	a2,0(a5)
    80002274:	f679                	bnez	a2,80002242 <procdump+0x56>
      state = "???";
    80002276:	864e                	mv	a2,s3
    80002278:	b7e9                	j	80002242 <procdump+0x56>
  }
}
    8000227a:	60a6                	ld	ra,72(sp)
    8000227c:	6406                	ld	s0,64(sp)
    8000227e:	74e2                	ld	s1,56(sp)
    80002280:	7942                	ld	s2,48(sp)
    80002282:	79a2                	ld	s3,40(sp)
    80002284:	7a02                	ld	s4,32(sp)
    80002286:	6ae2                	ld	s5,24(sp)
    80002288:	6b42                	ld	s6,16(sp)
    8000228a:	6ba2                	ld	s7,8(sp)
    8000228c:	6161                	add	sp,sp,80
    8000228e:	8082                	ret

0000000080002290 <swtch>:
    80002290:	00153023          	sd	ra,0(a0)
    80002294:	00253423          	sd	sp,8(a0)
    80002298:	e900                	sd	s0,16(a0)
    8000229a:	ed04                	sd	s1,24(a0)
    8000229c:	03253023          	sd	s2,32(a0)
    800022a0:	03353423          	sd	s3,40(a0)
    800022a4:	03453823          	sd	s4,48(a0)
    800022a8:	03553c23          	sd	s5,56(a0)
    800022ac:	05653023          	sd	s6,64(a0)
    800022b0:	05753423          	sd	s7,72(a0)
    800022b4:	05853823          	sd	s8,80(a0)
    800022b8:	05953c23          	sd	s9,88(a0)
    800022bc:	07a53023          	sd	s10,96(a0)
    800022c0:	07b53423          	sd	s11,104(a0)
    800022c4:	0005b083          	ld	ra,0(a1)
    800022c8:	0085b103          	ld	sp,8(a1)
    800022cc:	6980                	ld	s0,16(a1)
    800022ce:	6d84                	ld	s1,24(a1)
    800022d0:	0205b903          	ld	s2,32(a1)
    800022d4:	0285b983          	ld	s3,40(a1)
    800022d8:	0305ba03          	ld	s4,48(a1)
    800022dc:	0385ba83          	ld	s5,56(a1)
    800022e0:	0405bb03          	ld	s6,64(a1)
    800022e4:	0485bb83          	ld	s7,72(a1)
    800022e8:	0505bc03          	ld	s8,80(a1)
    800022ec:	0585bc83          	ld	s9,88(a1)
    800022f0:	0605bd03          	ld	s10,96(a1)
    800022f4:	0685bd83          	ld	s11,104(a1)
    800022f8:	8082                	ret

00000000800022fa <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800022fa:	1141                	add	sp,sp,-16
    800022fc:	e406                	sd	ra,8(sp)
    800022fe:	e022                	sd	s0,0(sp)
    80002300:	0800                	add	s0,sp,16
  initlock(&tickslock, "time");
    80002302:	00005597          	auipc	a1,0x5
    80002306:	02e58593          	add	a1,a1,46 # 80007330 <states.0+0x30>
    8000230a:	00013517          	auipc	a0,0x13
    8000230e:	59650513          	add	a0,a0,1430 # 800158a0 <tickslock>
    80002312:	80ffe0ef          	jal	80000b20 <initlock>
}
    80002316:	60a2                	ld	ra,8(sp)
    80002318:	6402                	ld	s0,0(sp)
    8000231a:	0141                	add	sp,sp,16
    8000231c:	8082                	ret

000000008000231e <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000231e:	1141                	add	sp,sp,-16
    80002320:	e422                	sd	s0,8(sp)
    80002322:	0800                	add	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002324:	00003797          	auipc	a5,0x3
    80002328:	d6c78793          	add	a5,a5,-660 # 80005090 <kernelvec>
    8000232c:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002330:	6422                	ld	s0,8(sp)
    80002332:	0141                	add	sp,sp,16
    80002334:	8082                	ret

0000000080002336 <usertrapret>:
//
// return to user space
//
void
usertrapret(void)
{
    80002336:	1141                	add	sp,sp,-16
    80002338:	e406                	sd	ra,8(sp)
    8000233a:	e022                	sd	s0,0(sp)
    8000233c:	0800                	add	s0,sp,16
  struct proc *p = myproc();
    8000233e:	cf2ff0ef          	jal	80001830 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002342:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002346:	9bf5                	and	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002348:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000234c:	00004697          	auipc	a3,0x4
    80002350:	cb468693          	add	a3,a3,-844 # 80006000 <_trampoline>
    80002354:	00004717          	auipc	a4,0x4
    80002358:	cac70713          	add	a4,a4,-852 # 80006000 <_trampoline>
    8000235c:	8f15                	sub	a4,a4,a3
    8000235e:	040007b7          	lui	a5,0x4000
    80002362:	17fd                	add	a5,a5,-1 # 3ffffff <_entry-0x7c000001>
    80002364:	07b2                	sll	a5,a5,0xc
    80002366:	973e                	add	a4,a4,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002368:	10571073          	csrw	stvec,a4
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    8000236c:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    8000236e:	18002673          	csrr	a2,satp
    80002372:	e310                	sd	a2,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002374:	6d30                	ld	a2,88(a0)
    80002376:	6138                	ld	a4,64(a0)
    80002378:	6585                	lui	a1,0x1
    8000237a:	972e                	add	a4,a4,a1
    8000237c:	e618                	sd	a4,8(a2)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000237e:	6d38                	ld	a4,88(a0)
    80002380:	00000617          	auipc	a2,0x0
    80002384:	10c60613          	add	a2,a2,268 # 8000248c <usertrap>
    80002388:	eb10                	sd	a2,16(a4)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    8000238a:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    8000238c:	8612                	mv	a2,tp
    8000238e:	f310                	sd	a2,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002390:	10002773          	csrr	a4,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002394:	eff77713          	and	a4,a4,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002398:	02076713          	or	a4,a4,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000239c:	10071073          	csrw	sstatus,a4
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800023a0:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    800023a2:	6f18                	ld	a4,24(a4)
    800023a4:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    800023a8:	6928                	ld	a0,80(a0)
    800023aa:	8131                	srl	a0,a0,0xc

  // jump to userret in trampoline.S at the top of memory, which 
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    800023ac:	00004717          	auipc	a4,0x4
    800023b0:	cf070713          	add	a4,a4,-784 # 8000609c <userret>
    800023b4:	8f15                	sub	a4,a4,a3
    800023b6:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    800023b8:	577d                	li	a4,-1
    800023ba:	177e                	sll	a4,a4,0x3f
    800023bc:	8d59                	or	a0,a0,a4
    800023be:	9782                	jalr	a5
}
    800023c0:	60a2                	ld	ra,8(sp)
    800023c2:	6402                	ld	s0,0(sp)
    800023c4:	0141                	add	sp,sp,16
    800023c6:	8082                	ret

00000000800023c8 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800023c8:	1101                	add	sp,sp,-32
    800023ca:	ec06                	sd	ra,24(sp)
    800023cc:	e822                	sd	s0,16(sp)
    800023ce:	e426                	sd	s1,8(sp)
    800023d0:	1000                	add	s0,sp,32
  if(cpuid() == 0){
    800023d2:	c32ff0ef          	jal	80001804 <cpuid>
    800023d6:	cd19                	beqz	a0,800023f4 <clockintr+0x2c>
  asm volatile("csrr %0, time" : "=r" (x) );
    800023d8:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800023dc:	000f4737          	lui	a4,0xf4
    800023e0:	24070713          	add	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800023e4:	97ba                	add	a5,a5,a4
  asm volatile("csrw stimecmp, %0" : : "r" (x));
    800023e6:	14d79073          	csrw	stimecmp,a5
}
    800023ea:	60e2                	ld	ra,24(sp)
    800023ec:	6442                	ld	s0,16(sp)
    800023ee:	64a2                	ld	s1,8(sp)
    800023f0:	6105                	add	sp,sp,32
    800023f2:	8082                	ret
    acquire(&tickslock);
    800023f4:	00013497          	auipc	s1,0x13
    800023f8:	4ac48493          	add	s1,s1,1196 # 800158a0 <tickslock>
    800023fc:	8526                	mv	a0,s1
    800023fe:	fa2fe0ef          	jal	80000ba0 <acquire>
    ticks++;
    80002402:	00005517          	auipc	a0,0x5
    80002406:	53e50513          	add	a0,a0,1342 # 80007940 <ticks>
    8000240a:	411c                	lw	a5,0(a0)
    8000240c:	2785                	addw	a5,a5,1
    8000240e:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    80002410:	a39ff0ef          	jal	80001e48 <wakeup>
    release(&tickslock);
    80002414:	8526                	mv	a0,s1
    80002416:	823fe0ef          	jal	80000c38 <release>
    8000241a:	bf7d                	j	800023d8 <clockintr+0x10>

000000008000241c <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000241c:	1101                	add	sp,sp,-32
    8000241e:	ec06                	sd	ra,24(sp)
    80002420:	e822                	sd	s0,16(sp)
    80002422:	e426                	sd	s1,8(sp)
    80002424:	1000                	add	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002426:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    8000242a:	57fd                	li	a5,-1
    8000242c:	17fe                	sll	a5,a5,0x3f
    8000242e:	07a5                	add	a5,a5,9
    80002430:	00f70d63          	beq	a4,a5,8000244a <devintr+0x2e>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    80002434:	57fd                	li	a5,-1
    80002436:	17fe                	sll	a5,a5,0x3f
    80002438:	0795                	add	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    8000243a:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    8000243c:	04f70463          	beq	a4,a5,80002484 <devintr+0x68>
  }
}
    80002440:	60e2                	ld	ra,24(sp)
    80002442:	6442                	ld	s0,16(sp)
    80002444:	64a2                	ld	s1,8(sp)
    80002446:	6105                	add	sp,sp,32
    80002448:	8082                	ret
    int irq = plic_claim();
    8000244a:	4ef020ef          	jal	80005138 <plic_claim>
    8000244e:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80002450:	47a9                	li	a5,10
    80002452:	02f50363          	beq	a0,a5,80002478 <devintr+0x5c>
    } else if(irq == VIRTIO0_IRQ){
    80002456:	4785                	li	a5,1
    80002458:	02f50363          	beq	a0,a5,8000247e <devintr+0x62>
    return 1;
    8000245c:	4505                	li	a0,1
    } else if(irq){
    8000245e:	d0ed                	beqz	s1,80002440 <devintr+0x24>
      printf("unexpected interrupt irq=%d\n", irq);
    80002460:	85a6                	mv	a1,s1
    80002462:	00005517          	auipc	a0,0x5
    80002466:	ed650513          	add	a0,a0,-298 # 80007338 <states.0+0x38>
    8000246a:	834fe0ef          	jal	8000049e <printf>
      plic_complete(irq);
    8000246e:	8526                	mv	a0,s1
    80002470:	4e9020ef          	jal	80005158 <plic_complete>
    return 1;
    80002474:	4505                	li	a0,1
    80002476:	b7e9                	j	80002440 <devintr+0x24>
      uartintr();
    80002478:	d3afe0ef          	jal	800009b2 <uartintr>
    if(irq)
    8000247c:	bfcd                	j	8000246e <devintr+0x52>
      virtio_disk_intr();
    8000247e:	144030ef          	jal	800055c2 <virtio_disk_intr>
    if(irq)
    80002482:	b7f5                	j	8000246e <devintr+0x52>
    clockintr();
    80002484:	f45ff0ef          	jal	800023c8 <clockintr>
    return 2;
    80002488:	4509                	li	a0,2
    8000248a:	bf5d                	j	80002440 <devintr+0x24>

000000008000248c <usertrap>:
{
    8000248c:	1101                	add	sp,sp,-32
    8000248e:	ec06                	sd	ra,24(sp)
    80002490:	e822                	sd	s0,16(sp)
    80002492:	e426                	sd	s1,8(sp)
    80002494:	e04a                	sd	s2,0(sp)
    80002496:	1000                	add	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002498:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    8000249c:	1007f793          	and	a5,a5,256
    800024a0:	ef85                	bnez	a5,800024d8 <usertrap+0x4c>
  asm volatile("csrw stvec, %0" : : "r" (x));
    800024a2:	00003797          	auipc	a5,0x3
    800024a6:	bee78793          	add	a5,a5,-1042 # 80005090 <kernelvec>
    800024aa:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800024ae:	b82ff0ef          	jal	80001830 <myproc>
    800024b2:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800024b4:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800024b6:	14102773          	csrr	a4,sepc
    800024ba:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    800024bc:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    800024c0:	47a1                	li	a5,8
    800024c2:	02f70163          	beq	a4,a5,800024e4 <usertrap+0x58>
  } else if((which_dev = devintr()) != 0){
    800024c6:	f57ff0ef          	jal	8000241c <devintr>
    800024ca:	892a                	mv	s2,a0
    800024cc:	c135                	beqz	a0,80002530 <usertrap+0xa4>
  if(killed(p))
    800024ce:	8526                	mv	a0,s1
    800024d0:	b65ff0ef          	jal	80002034 <killed>
    800024d4:	cd1d                	beqz	a0,80002512 <usertrap+0x86>
    800024d6:	a81d                	j	8000250c <usertrap+0x80>
    panic("usertrap: not from user mode");
    800024d8:	00005517          	auipc	a0,0x5
    800024dc:	e8050513          	add	a0,a0,-384 # 80007358 <states.0+0x58>
    800024e0:	a7efe0ef          	jal	8000075e <panic>
    if(killed(p))
    800024e4:	b51ff0ef          	jal	80002034 <killed>
    800024e8:	e121                	bnez	a0,80002528 <usertrap+0x9c>
    p->trapframe->epc += 4;
    800024ea:	6cb8                	ld	a4,88(s1)
    800024ec:	6f1c                	ld	a5,24(a4)
    800024ee:	0791                	add	a5,a5,4
    800024f0:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800024f2:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800024f6:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800024fa:	10079073          	csrw	sstatus,a5
    syscall();
    800024fe:	248000ef          	jal	80002746 <syscall>
  if(killed(p))
    80002502:	8526                	mv	a0,s1
    80002504:	b31ff0ef          	jal	80002034 <killed>
    80002508:	c901                	beqz	a0,80002518 <usertrap+0x8c>
    8000250a:	4901                	li	s2,0
    exit(-1);
    8000250c:	557d                	li	a0,-1
    8000250e:	9fbff0ef          	jal	80001f08 <exit>
  if(which_dev == 2)
    80002512:	4789                	li	a5,2
    80002514:	04f90563          	beq	s2,a5,8000255e <usertrap+0xd2>
  usertrapret();
    80002518:	e1fff0ef          	jal	80002336 <usertrapret>
}
    8000251c:	60e2                	ld	ra,24(sp)
    8000251e:	6442                	ld	s0,16(sp)
    80002520:	64a2                	ld	s1,8(sp)
    80002522:	6902                	ld	s2,0(sp)
    80002524:	6105                	add	sp,sp,32
    80002526:	8082                	ret
      exit(-1);
    80002528:	557d                	li	a0,-1
    8000252a:	9dfff0ef          	jal	80001f08 <exit>
    8000252e:	bf75                	j	800024ea <usertrap+0x5e>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002530:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80002534:	5890                	lw	a2,48(s1)
    80002536:	00005517          	auipc	a0,0x5
    8000253a:	e4250513          	add	a0,a0,-446 # 80007378 <states.0+0x78>
    8000253e:	f61fd0ef          	jal	8000049e <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002542:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002546:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    8000254a:	00005517          	auipc	a0,0x5
    8000254e:	e5e50513          	add	a0,a0,-418 # 800073a8 <states.0+0xa8>
    80002552:	f4dfd0ef          	jal	8000049e <printf>
    setkilled(p);
    80002556:	8526                	mv	a0,s1
    80002558:	ab9ff0ef          	jal	80002010 <setkilled>
    8000255c:	b75d                	j	80002502 <usertrap+0x76>
    yield();
    8000255e:	873ff0ef          	jal	80001dd0 <yield>
    80002562:	bf5d                	j	80002518 <usertrap+0x8c>

0000000080002564 <kerneltrap>:
{
    80002564:	7179                	add	sp,sp,-48
    80002566:	f406                	sd	ra,40(sp)
    80002568:	f022                	sd	s0,32(sp)
    8000256a:	ec26                	sd	s1,24(sp)
    8000256c:	e84a                	sd	s2,16(sp)
    8000256e:	e44e                	sd	s3,8(sp)
    80002570:	1800                	add	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002572:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002576:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    8000257a:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    8000257e:	1004f793          	and	a5,s1,256
    80002582:	c795                	beqz	a5,800025ae <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002584:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002588:	8b89                	and	a5,a5,2
  if(intr_get() != 0)
    8000258a:	eb85                	bnez	a5,800025ba <kerneltrap+0x56>
  if((which_dev = devintr()) == 0){
    8000258c:	e91ff0ef          	jal	8000241c <devintr>
    80002590:	c91d                	beqz	a0,800025c6 <kerneltrap+0x62>
  if(which_dev == 2 && myproc() != 0)
    80002592:	4789                	li	a5,2
    80002594:	04f50a63          	beq	a0,a5,800025e8 <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002598:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000259c:	10049073          	csrw	sstatus,s1
}
    800025a0:	70a2                	ld	ra,40(sp)
    800025a2:	7402                	ld	s0,32(sp)
    800025a4:	64e2                	ld	s1,24(sp)
    800025a6:	6942                	ld	s2,16(sp)
    800025a8:	69a2                	ld	s3,8(sp)
    800025aa:	6145                	add	sp,sp,48
    800025ac:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800025ae:	00005517          	auipc	a0,0x5
    800025b2:	e2250513          	add	a0,a0,-478 # 800073d0 <states.0+0xd0>
    800025b6:	9a8fe0ef          	jal	8000075e <panic>
    panic("kerneltrap: interrupts enabled");
    800025ba:	00005517          	auipc	a0,0x5
    800025be:	e3e50513          	add	a0,a0,-450 # 800073f8 <states.0+0xf8>
    800025c2:	99cfe0ef          	jal	8000075e <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800025c6:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    800025ca:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    800025ce:	85ce                	mv	a1,s3
    800025d0:	00005517          	auipc	a0,0x5
    800025d4:	e4850513          	add	a0,a0,-440 # 80007418 <states.0+0x118>
    800025d8:	ec7fd0ef          	jal	8000049e <printf>
    panic("kerneltrap");
    800025dc:	00005517          	auipc	a0,0x5
    800025e0:	e6450513          	add	a0,a0,-412 # 80007440 <states.0+0x140>
    800025e4:	97afe0ef          	jal	8000075e <panic>
  if(which_dev == 2 && myproc() != 0)
    800025e8:	a48ff0ef          	jal	80001830 <myproc>
    800025ec:	d555                	beqz	a0,80002598 <kerneltrap+0x34>
    yield();
    800025ee:	fe2ff0ef          	jal	80001dd0 <yield>
    800025f2:	b75d                	j	80002598 <kerneltrap+0x34>

00000000800025f4 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    800025f4:	1101                	add	sp,sp,-32
    800025f6:	ec06                	sd	ra,24(sp)
    800025f8:	e822                	sd	s0,16(sp)
    800025fa:	e426                	sd	s1,8(sp)
    800025fc:	1000                	add	s0,sp,32
    800025fe:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002600:	a30ff0ef          	jal	80001830 <myproc>
  switch (n) {
    80002604:	4795                	li	a5,5
    80002606:	0497e163          	bltu	a5,s1,80002648 <argraw+0x54>
    8000260a:	048a                	sll	s1,s1,0x2
    8000260c:	00005717          	auipc	a4,0x5
    80002610:	e6c70713          	add	a4,a4,-404 # 80007478 <states.0+0x178>
    80002614:	94ba                	add	s1,s1,a4
    80002616:	409c                	lw	a5,0(s1)
    80002618:	97ba                	add	a5,a5,a4
    8000261a:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    8000261c:	6d3c                	ld	a5,88(a0)
    8000261e:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002620:	60e2                	ld	ra,24(sp)
    80002622:	6442                	ld	s0,16(sp)
    80002624:	64a2                	ld	s1,8(sp)
    80002626:	6105                	add	sp,sp,32
    80002628:	8082                	ret
    return p->trapframe->a1;
    8000262a:	6d3c                	ld	a5,88(a0)
    8000262c:	7fa8                	ld	a0,120(a5)
    8000262e:	bfcd                	j	80002620 <argraw+0x2c>
    return p->trapframe->a2;
    80002630:	6d3c                	ld	a5,88(a0)
    80002632:	63c8                	ld	a0,128(a5)
    80002634:	b7f5                	j	80002620 <argraw+0x2c>
    return p->trapframe->a3;
    80002636:	6d3c                	ld	a5,88(a0)
    80002638:	67c8                	ld	a0,136(a5)
    8000263a:	b7dd                	j	80002620 <argraw+0x2c>
    return p->trapframe->a4;
    8000263c:	6d3c                	ld	a5,88(a0)
    8000263e:	6bc8                	ld	a0,144(a5)
    80002640:	b7c5                	j	80002620 <argraw+0x2c>
    return p->trapframe->a5;
    80002642:	6d3c                	ld	a5,88(a0)
    80002644:	6fc8                	ld	a0,152(a5)
    80002646:	bfe9                	j	80002620 <argraw+0x2c>
  panic("argraw");
    80002648:	00005517          	auipc	a0,0x5
    8000264c:	e0850513          	add	a0,a0,-504 # 80007450 <states.0+0x150>
    80002650:	90efe0ef          	jal	8000075e <panic>

0000000080002654 <fetchaddr>:
{
    80002654:	1101                	add	sp,sp,-32
    80002656:	ec06                	sd	ra,24(sp)
    80002658:	e822                	sd	s0,16(sp)
    8000265a:	e426                	sd	s1,8(sp)
    8000265c:	e04a                	sd	s2,0(sp)
    8000265e:	1000                	add	s0,sp,32
    80002660:	84aa                	mv	s1,a0
    80002662:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002664:	9ccff0ef          	jal	80001830 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002668:	653c                	ld	a5,72(a0)
    8000266a:	02f4f663          	bgeu	s1,a5,80002696 <fetchaddr+0x42>
    8000266e:	00848713          	add	a4,s1,8
    80002672:	02e7e463          	bltu	a5,a4,8000269a <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002676:	46a1                	li	a3,8
    80002678:	8626                	mv	a2,s1
    8000267a:	85ca                	mv	a1,s2
    8000267c:	6928                	ld	a0,80(a0)
    8000267e:	f23fe0ef          	jal	800015a0 <copyin>
    80002682:	00a03533          	snez	a0,a0
    80002686:	40a00533          	neg	a0,a0
}
    8000268a:	60e2                	ld	ra,24(sp)
    8000268c:	6442                	ld	s0,16(sp)
    8000268e:	64a2                	ld	s1,8(sp)
    80002690:	6902                	ld	s2,0(sp)
    80002692:	6105                	add	sp,sp,32
    80002694:	8082                	ret
    return -1;
    80002696:	557d                	li	a0,-1
    80002698:	bfcd                	j	8000268a <fetchaddr+0x36>
    8000269a:	557d                	li	a0,-1
    8000269c:	b7fd                	j	8000268a <fetchaddr+0x36>

000000008000269e <fetchstr>:
{
    8000269e:	7179                	add	sp,sp,-48
    800026a0:	f406                	sd	ra,40(sp)
    800026a2:	f022                	sd	s0,32(sp)
    800026a4:	ec26                	sd	s1,24(sp)
    800026a6:	e84a                	sd	s2,16(sp)
    800026a8:	e44e                	sd	s3,8(sp)
    800026aa:	1800                	add	s0,sp,48
    800026ac:	892a                	mv	s2,a0
    800026ae:	84ae                	mv	s1,a1
    800026b0:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    800026b2:	97eff0ef          	jal	80001830 <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    800026b6:	86ce                	mv	a3,s3
    800026b8:	864a                	mv	a2,s2
    800026ba:	85a6                	mv	a1,s1
    800026bc:	6928                	ld	a0,80(a0)
    800026be:	f69fe0ef          	jal	80001626 <copyinstr>
    800026c2:	00054c63          	bltz	a0,800026da <fetchstr+0x3c>
  return strlen(buf);
    800026c6:	8526                	mv	a0,s1
    800026c8:	f22fe0ef          	jal	80000dea <strlen>
}
    800026cc:	70a2                	ld	ra,40(sp)
    800026ce:	7402                	ld	s0,32(sp)
    800026d0:	64e2                	ld	s1,24(sp)
    800026d2:	6942                	ld	s2,16(sp)
    800026d4:	69a2                	ld	s3,8(sp)
    800026d6:	6145                	add	sp,sp,48
    800026d8:	8082                	ret
    return -1;
    800026da:	557d                	li	a0,-1
    800026dc:	bfc5                	j	800026cc <fetchstr+0x2e>

00000000800026de <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    800026de:	1101                	add	sp,sp,-32
    800026e0:	ec06                	sd	ra,24(sp)
    800026e2:	e822                	sd	s0,16(sp)
    800026e4:	e426                	sd	s1,8(sp)
    800026e6:	1000                	add	s0,sp,32
    800026e8:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800026ea:	f0bff0ef          	jal	800025f4 <argraw>
    800026ee:	c088                	sw	a0,0(s1)
}
    800026f0:	60e2                	ld	ra,24(sp)
    800026f2:	6442                	ld	s0,16(sp)
    800026f4:	64a2                	ld	s1,8(sp)
    800026f6:	6105                	add	sp,sp,32
    800026f8:	8082                	ret

00000000800026fa <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    800026fa:	1101                	add	sp,sp,-32
    800026fc:	ec06                	sd	ra,24(sp)
    800026fe:	e822                	sd	s0,16(sp)
    80002700:	e426                	sd	s1,8(sp)
    80002702:	1000                	add	s0,sp,32
    80002704:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002706:	eefff0ef          	jal	800025f4 <argraw>
    8000270a:	e088                	sd	a0,0(s1)
}
    8000270c:	60e2                	ld	ra,24(sp)
    8000270e:	6442                	ld	s0,16(sp)
    80002710:	64a2                	ld	s1,8(sp)
    80002712:	6105                	add	sp,sp,32
    80002714:	8082                	ret

0000000080002716 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002716:	7179                	add	sp,sp,-48
    80002718:	f406                	sd	ra,40(sp)
    8000271a:	f022                	sd	s0,32(sp)
    8000271c:	ec26                	sd	s1,24(sp)
    8000271e:	e84a                	sd	s2,16(sp)
    80002720:	1800                	add	s0,sp,48
    80002722:	84ae                	mv	s1,a1
    80002724:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    80002726:	fd840593          	add	a1,s0,-40
    8000272a:	fd1ff0ef          	jal	800026fa <argaddr>
  return fetchstr(addr, buf, max);
    8000272e:	864a                	mv	a2,s2
    80002730:	85a6                	mv	a1,s1
    80002732:	fd843503          	ld	a0,-40(s0)
    80002736:	f69ff0ef          	jal	8000269e <fetchstr>
}
    8000273a:	70a2                	ld	ra,40(sp)
    8000273c:	7402                	ld	s0,32(sp)
    8000273e:	64e2                	ld	s1,24(sp)
    80002740:	6942                	ld	s2,16(sp)
    80002742:	6145                	add	sp,sp,48
    80002744:	8082                	ret

0000000080002746 <syscall>:
[SYS_setpri]  sys_setpri,
};

void
syscall(void)
{
    80002746:	1101                	add	sp,sp,-32
    80002748:	ec06                	sd	ra,24(sp)
    8000274a:	e822                	sd	s0,16(sp)
    8000274c:	e426                	sd	s1,8(sp)
    8000274e:	e04a                	sd	s2,0(sp)
    80002750:	1000                	add	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002752:	8deff0ef          	jal	80001830 <myproc>
    80002756:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002758:	05853903          	ld	s2,88(a0)
    8000275c:	0a893783          	ld	a5,168(s2)
    80002760:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002764:	37fd                	addw	a5,a5,-1
    80002766:	475d                	li	a4,23
    80002768:	00f76f63          	bltu	a4,a5,80002786 <syscall+0x40>
    8000276c:	00369713          	sll	a4,a3,0x3
    80002770:	00005797          	auipc	a5,0x5
    80002774:	d2078793          	add	a5,a5,-736 # 80007490 <syscalls>
    80002778:	97ba                	add	a5,a5,a4
    8000277a:	639c                	ld	a5,0(a5)
    8000277c:	c789                	beqz	a5,80002786 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    8000277e:	9782                	jalr	a5
    80002780:	06a93823          	sd	a0,112(s2)
    80002784:	a829                	j	8000279e <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002786:	15848613          	add	a2,s1,344
    8000278a:	588c                	lw	a1,48(s1)
    8000278c:	00005517          	auipc	a0,0x5
    80002790:	ccc50513          	add	a0,a0,-820 # 80007458 <states.0+0x158>
    80002794:	d0bfd0ef          	jal	8000049e <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002798:	6cbc                	ld	a5,88(s1)
    8000279a:	577d                	li	a4,-1
    8000279c:	fbb8                	sd	a4,112(a5)
  }
}
    8000279e:	60e2                	ld	ra,24(sp)
    800027a0:	6442                	ld	s0,16(sp)
    800027a2:	64a2                	ld	s1,8(sp)
    800027a4:	6902                	ld	s2,0(sp)
    800027a6:	6105                	add	sp,sp,32
    800027a8:	8082                	ret

00000000800027aa <sys_exit>:
#include "spinlock.h"
#include "proc.h"

uint64
sys_exit(void)
{
    800027aa:	1101                	add	sp,sp,-32
    800027ac:	ec06                	sd	ra,24(sp)
    800027ae:	e822                	sd	s0,16(sp)
    800027b0:	1000                	add	s0,sp,32
  int n;
  argint(0, &n);
    800027b2:	fec40593          	add	a1,s0,-20
    800027b6:	4501                	li	a0,0
    800027b8:	f27ff0ef          	jal	800026de <argint>
  exit(n);
    800027bc:	fec42503          	lw	a0,-20(s0)
    800027c0:	f48ff0ef          	jal	80001f08 <exit>
  return 0;  // not reached
}
    800027c4:	4501                	li	a0,0
    800027c6:	60e2                	ld	ra,24(sp)
    800027c8:	6442                	ld	s0,16(sp)
    800027ca:	6105                	add	sp,sp,32
    800027cc:	8082                	ret

00000000800027ce <sys_getpid>:

uint64
sys_getpid(void)
{
    800027ce:	1141                	add	sp,sp,-16
    800027d0:	e406                	sd	ra,8(sp)
    800027d2:	e022                	sd	s0,0(sp)
    800027d4:	0800                	add	s0,sp,16
  return myproc()->pid;
    800027d6:	85aff0ef          	jal	80001830 <myproc>
}
    800027da:	5908                	lw	a0,48(a0)
    800027dc:	60a2                	ld	ra,8(sp)
    800027de:	6402                	ld	s0,0(sp)
    800027e0:	0141                	add	sp,sp,16
    800027e2:	8082                	ret

00000000800027e4 <sys_fork>:

uint64
sys_fork(void)
{
    800027e4:	1141                	add	sp,sp,-16
    800027e6:	e406                	sd	ra,8(sp)
    800027e8:	e022                	sd	s0,0(sp)
    800027ea:	0800                	add	s0,sp,16
  return fork();
    800027ec:	b6aff0ef          	jal	80001b56 <fork>
}
    800027f0:	60a2                	ld	ra,8(sp)
    800027f2:	6402                	ld	s0,0(sp)
    800027f4:	0141                	add	sp,sp,16
    800027f6:	8082                	ret

00000000800027f8 <sys_wait>:

uint64
sys_wait(void)
{
    800027f8:	1101                	add	sp,sp,-32
    800027fa:	ec06                	sd	ra,24(sp)
    800027fc:	e822                	sd	s0,16(sp)
    800027fe:	1000                	add	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002800:	fe840593          	add	a1,s0,-24
    80002804:	4501                	li	a0,0
    80002806:	ef5ff0ef          	jal	800026fa <argaddr>
  return wait(p);
    8000280a:	fe843503          	ld	a0,-24(s0)
    8000280e:	851ff0ef          	jal	8000205e <wait>
}
    80002812:	60e2                	ld	ra,24(sp)
    80002814:	6442                	ld	s0,16(sp)
    80002816:	6105                	add	sp,sp,32
    80002818:	8082                	ret

000000008000281a <sys_sbrk>:

uint64
sys_sbrk(void)
{
    8000281a:	7179                	add	sp,sp,-48
    8000281c:	f406                	sd	ra,40(sp)
    8000281e:	f022                	sd	s0,32(sp)
    80002820:	ec26                	sd	s1,24(sp)
    80002822:	1800                	add	s0,sp,48
  uint64 addr;
  int n;

  argint(0, &n);
    80002824:	fdc40593          	add	a1,s0,-36
    80002828:	4501                	li	a0,0
    8000282a:	eb5ff0ef          	jal	800026de <argint>
  addr = myproc()->sz;
    8000282e:	802ff0ef          	jal	80001830 <myproc>
    80002832:	6524                	ld	s1,72(a0)
  if(growproc(n) < 0)
    80002834:	fdc42503          	lw	a0,-36(s0)
    80002838:	aceff0ef          	jal	80001b06 <growproc>
    8000283c:	00054863          	bltz	a0,8000284c <sys_sbrk+0x32>
    return -1;
  return addr;
}
    80002840:	8526                	mv	a0,s1
    80002842:	70a2                	ld	ra,40(sp)
    80002844:	7402                	ld	s0,32(sp)
    80002846:	64e2                	ld	s1,24(sp)
    80002848:	6145                	add	sp,sp,48
    8000284a:	8082                	ret
    return -1;
    8000284c:	54fd                	li	s1,-1
    8000284e:	bfcd                	j	80002840 <sys_sbrk+0x26>

0000000080002850 <sys_sleep>:

uint64
sys_sleep(void)
{
    80002850:	7139                	add	sp,sp,-64
    80002852:	fc06                	sd	ra,56(sp)
    80002854:	f822                	sd	s0,48(sp)
    80002856:	f426                	sd	s1,40(sp)
    80002858:	f04a                	sd	s2,32(sp)
    8000285a:	ec4e                	sd	s3,24(sp)
    8000285c:	0080                	add	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    8000285e:	fcc40593          	add	a1,s0,-52
    80002862:	4501                	li	a0,0
    80002864:	e7bff0ef          	jal	800026de <argint>
  if(n < 0)
    80002868:	fcc42783          	lw	a5,-52(s0)
    8000286c:	0607c563          	bltz	a5,800028d6 <sys_sleep+0x86>
    n = 0;
  acquire(&tickslock);
    80002870:	00013517          	auipc	a0,0x13
    80002874:	03050513          	add	a0,a0,48 # 800158a0 <tickslock>
    80002878:	b28fe0ef          	jal	80000ba0 <acquire>
  ticks0 = ticks;
    8000287c:	00005917          	auipc	s2,0x5
    80002880:	0c492903          	lw	s2,196(s2) # 80007940 <ticks>
  while(ticks - ticks0 < n){
    80002884:	fcc42783          	lw	a5,-52(s0)
    80002888:	cb8d                	beqz	a5,800028ba <sys_sleep+0x6a>
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    8000288a:	00013997          	auipc	s3,0x13
    8000288e:	01698993          	add	s3,s3,22 # 800158a0 <tickslock>
    80002892:	00005497          	auipc	s1,0x5
    80002896:	0ae48493          	add	s1,s1,174 # 80007940 <ticks>
    if(killed(myproc())){
    8000289a:	f97fe0ef          	jal	80001830 <myproc>
    8000289e:	f96ff0ef          	jal	80002034 <killed>
    800028a2:	ed0d                	bnez	a0,800028dc <sys_sleep+0x8c>
    sleep(&ticks, &tickslock);
    800028a4:	85ce                	mv	a1,s3
    800028a6:	8526                	mv	a0,s1
    800028a8:	d54ff0ef          	jal	80001dfc <sleep>
  while(ticks - ticks0 < n){
    800028ac:	409c                	lw	a5,0(s1)
    800028ae:	412787bb          	subw	a5,a5,s2
    800028b2:	fcc42703          	lw	a4,-52(s0)
    800028b6:	fee7e2e3          	bltu	a5,a4,8000289a <sys_sleep+0x4a>
  }
  release(&tickslock);
    800028ba:	00013517          	auipc	a0,0x13
    800028be:	fe650513          	add	a0,a0,-26 # 800158a0 <tickslock>
    800028c2:	b76fe0ef          	jal	80000c38 <release>
  return 0;
    800028c6:	4501                	li	a0,0
}
    800028c8:	70e2                	ld	ra,56(sp)
    800028ca:	7442                	ld	s0,48(sp)
    800028cc:	74a2                	ld	s1,40(sp)
    800028ce:	7902                	ld	s2,32(sp)
    800028d0:	69e2                	ld	s3,24(sp)
    800028d2:	6121                	add	sp,sp,64
    800028d4:	8082                	ret
    n = 0;
    800028d6:	fc042623          	sw	zero,-52(s0)
    800028da:	bf59                	j	80002870 <sys_sleep+0x20>
      release(&tickslock);
    800028dc:	00013517          	auipc	a0,0x13
    800028e0:	fc450513          	add	a0,a0,-60 # 800158a0 <tickslock>
    800028e4:	b54fe0ef          	jal	80000c38 <release>
      return -1;
    800028e8:	557d                	li	a0,-1
    800028ea:	bff9                	j	800028c8 <sys_sleep+0x78>

00000000800028ec <sys_kill>:

uint64
sys_kill(void)
{
    800028ec:	1101                	add	sp,sp,-32
    800028ee:	ec06                	sd	ra,24(sp)
    800028f0:	e822                	sd	s0,16(sp)
    800028f2:	1000                	add	s0,sp,32
  int pid;

  argint(0, &pid);
    800028f4:	fec40593          	add	a1,s0,-20
    800028f8:	4501                	li	a0,0
    800028fa:	de5ff0ef          	jal	800026de <argint>
  return kill(pid);
    800028fe:	fec42503          	lw	a0,-20(s0)
    80002902:	ea8ff0ef          	jal	80001faa <kill>
}
    80002906:	60e2                	ld	ra,24(sp)
    80002908:	6442                	ld	s0,16(sp)
    8000290a:	6105                	add	sp,sp,32
    8000290c:	8082                	ret

000000008000290e <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    8000290e:	1101                	add	sp,sp,-32
    80002910:	ec06                	sd	ra,24(sp)
    80002912:	e822                	sd	s0,16(sp)
    80002914:	e426                	sd	s1,8(sp)
    80002916:	1000                	add	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002918:	00013517          	auipc	a0,0x13
    8000291c:	f8850513          	add	a0,a0,-120 # 800158a0 <tickslock>
    80002920:	a80fe0ef          	jal	80000ba0 <acquire>
  xticks = ticks;
    80002924:	00005497          	auipc	s1,0x5
    80002928:	01c4a483          	lw	s1,28(s1) # 80007940 <ticks>
  release(&tickslock);
    8000292c:	00013517          	auipc	a0,0x13
    80002930:	f7450513          	add	a0,a0,-140 # 800158a0 <tickslock>
    80002934:	b04fe0ef          	jal	80000c38 <release>
  return xticks;
}
    80002938:	02049513          	sll	a0,s1,0x20
    8000293c:	9101                	srl	a0,a0,0x20
    8000293e:	60e2                	ld	ra,24(sp)
    80002940:	6442                	ld	s0,16(sp)
    80002942:	64a2                	ld	s1,8(sp)
    80002944:	6105                	add	sp,sp,32
    80002946:	8082                	ret

0000000080002948 <sys_nice>:

// In kernel/sysproc.c

uint64
sys_nice(void)
{
    80002948:	1101                	add	sp,sp,-32
    8000294a:	ec06                	sd	ra,24(sp)
    8000294c:	e822                	sd	s0,16(sp)
    8000294e:	1000                	add	s0,sp,32
  int incr;
  argint(0, &incr);
    80002950:	fec40593          	add	a1,s0,-20
    80002954:	4501                	li	a0,0
    80002956:	d89ff0ef          	jal	800026de <argint>

  struct proc *p = myproc();
    8000295a:	ed7fe0ef          	jal	80001830 <myproc>
  int new_priority = p->priority + incr;
    8000295e:	5958                	lw	a4,52(a0)
    80002960:	fec42783          	lw	a5,-20(s0)
    80002964:	9fb9                	addw	a5,a5,a4

  if(new_priority < 0 || new_priority >= NUMPRI){
    80002966:	0007869b          	sext.w	a3,a5
    8000296a:	4711                	li	a4,4
    8000296c:	00d76863          	bltu	a4,a3,8000297c <sys_nice+0x34>
    printf("Error: Priority out of range\n");
    return -1;
  }

  p->priority = new_priority;
    80002970:	d95c                	sw	a5,52(a0)
  return 0;
    80002972:	4501                	li	a0,0
}
    80002974:	60e2                	ld	ra,24(sp)
    80002976:	6442                	ld	s0,16(sp)
    80002978:	6105                	add	sp,sp,32
    8000297a:	8082                	ret
    printf("Error: Priority out of range\n");
    8000297c:	00005517          	auipc	a0,0x5
    80002980:	bdc50513          	add	a0,a0,-1060 # 80007558 <syscalls+0xc8>
    80002984:	b1bfd0ef          	jal	8000049e <printf>
    return -1;
    80002988:	557d                	li	a0,-1
    8000298a:	b7ed                	j	80002974 <sys_nice+0x2c>

000000008000298c <sys_getpri>:

uint64
sys_getpri(void)
{
    8000298c:	1141                	add	sp,sp,-16
    8000298e:	e406                	sd	ra,8(sp)
    80002990:	e022                	sd	s0,0(sp)
    80002992:	0800                	add	s0,sp,16
  struct proc *p = myproc();
    80002994:	e9dfe0ef          	jal	80001830 <myproc>
  return p->priority;
}
    80002998:	5948                	lw	a0,52(a0)
    8000299a:	60a2                	ld	ra,8(sp)
    8000299c:	6402                	ld	s0,0(sp)
    8000299e:	0141                	add	sp,sp,16
    800029a0:	8082                	ret

00000000800029a2 <sys_setpri>:

uint64
sys_setpri(void)
{
    800029a2:	1101                	add	sp,sp,-32
    800029a4:	ec06                	sd	ra,24(sp)
    800029a6:	e822                	sd	s0,16(sp)
    800029a8:	1000                	add	s0,sp,32
  int new_priority;
  argint(0, &new_priority);
    800029aa:	fec40593          	add	a1,s0,-20
    800029ae:	4501                	li	a0,0
    800029b0:	d2fff0ef          	jal	800026de <argint>

  if(new_priority < 0 || new_priority >= NUMPRI){
    800029b4:	fec42703          	lw	a4,-20(s0)
    800029b8:	4791                	li	a5,4
    800029ba:	00e7ec63          	bltu	a5,a4,800029d2 <sys_setpri+0x30>
    printf("Error: Priority out of range\n");
    return -1;
  }

  struct proc *p = myproc();
    800029be:	e73fe0ef          	jal	80001830 <myproc>
  p->priority = new_priority;
    800029c2:	fec42783          	lw	a5,-20(s0)
    800029c6:	d95c                	sw	a5,52(a0)
  return 0;
    800029c8:	4501                	li	a0,0
}
    800029ca:	60e2                	ld	ra,24(sp)
    800029cc:	6442                	ld	s0,16(sp)
    800029ce:	6105                	add	sp,sp,32
    800029d0:	8082                	ret
    printf("Error: Priority out of range\n");
    800029d2:	00005517          	auipc	a0,0x5
    800029d6:	b8650513          	add	a0,a0,-1146 # 80007558 <syscalls+0xc8>
    800029da:	ac5fd0ef          	jal	8000049e <printf>
    return -1;
    800029de:	557d                	li	a0,-1
    800029e0:	b7ed                	j	800029ca <sys_setpri+0x28>

00000000800029e2 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    800029e2:	7179                	add	sp,sp,-48
    800029e4:	f406                	sd	ra,40(sp)
    800029e6:	f022                	sd	s0,32(sp)
    800029e8:	ec26                	sd	s1,24(sp)
    800029ea:	e84a                	sd	s2,16(sp)
    800029ec:	e44e                	sd	s3,8(sp)
    800029ee:	e052                	sd	s4,0(sp)
    800029f0:	1800                	add	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    800029f2:	00005597          	auipc	a1,0x5
    800029f6:	b8658593          	add	a1,a1,-1146 # 80007578 <syscalls+0xe8>
    800029fa:	00013517          	auipc	a0,0x13
    800029fe:	ebe50513          	add	a0,a0,-322 # 800158b8 <bcache>
    80002a02:	91efe0ef          	jal	80000b20 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002a06:	0001b797          	auipc	a5,0x1b
    80002a0a:	eb278793          	add	a5,a5,-334 # 8001d8b8 <bcache+0x8000>
    80002a0e:	0001b717          	auipc	a4,0x1b
    80002a12:	11270713          	add	a4,a4,274 # 8001db20 <bcache+0x8268>
    80002a16:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002a1a:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002a1e:	00013497          	auipc	s1,0x13
    80002a22:	eb248493          	add	s1,s1,-334 # 800158d0 <bcache+0x18>
    b->next = bcache.head.next;
    80002a26:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002a28:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002a2a:	00005a17          	auipc	s4,0x5
    80002a2e:	b56a0a13          	add	s4,s4,-1194 # 80007580 <syscalls+0xf0>
    b->next = bcache.head.next;
    80002a32:	2b893783          	ld	a5,696(s2)
    80002a36:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002a38:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002a3c:	85d2                	mv	a1,s4
    80002a3e:	01048513          	add	a0,s1,16
    80002a42:	1f6010ef          	jal	80003c38 <initsleeplock>
    bcache.head.next->prev = b;
    80002a46:	2b893783          	ld	a5,696(s2)
    80002a4a:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002a4c:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002a50:	45848493          	add	s1,s1,1112
    80002a54:	fd349fe3          	bne	s1,s3,80002a32 <binit+0x50>
  }
}
    80002a58:	70a2                	ld	ra,40(sp)
    80002a5a:	7402                	ld	s0,32(sp)
    80002a5c:	64e2                	ld	s1,24(sp)
    80002a5e:	6942                	ld	s2,16(sp)
    80002a60:	69a2                	ld	s3,8(sp)
    80002a62:	6a02                	ld	s4,0(sp)
    80002a64:	6145                	add	sp,sp,48
    80002a66:	8082                	ret

0000000080002a68 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002a68:	7179                	add	sp,sp,-48
    80002a6a:	f406                	sd	ra,40(sp)
    80002a6c:	f022                	sd	s0,32(sp)
    80002a6e:	ec26                	sd	s1,24(sp)
    80002a70:	e84a                	sd	s2,16(sp)
    80002a72:	e44e                	sd	s3,8(sp)
    80002a74:	1800                	add	s0,sp,48
    80002a76:	892a                	mv	s2,a0
    80002a78:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002a7a:	00013517          	auipc	a0,0x13
    80002a7e:	e3e50513          	add	a0,a0,-450 # 800158b8 <bcache>
    80002a82:	91efe0ef          	jal	80000ba0 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002a86:	0001b497          	auipc	s1,0x1b
    80002a8a:	0ea4b483          	ld	s1,234(s1) # 8001db70 <bcache+0x82b8>
    80002a8e:	0001b797          	auipc	a5,0x1b
    80002a92:	09278793          	add	a5,a5,146 # 8001db20 <bcache+0x8268>
    80002a96:	02f48b63          	beq	s1,a5,80002acc <bread+0x64>
    80002a9a:	873e                	mv	a4,a5
    80002a9c:	a021                	j	80002aa4 <bread+0x3c>
    80002a9e:	68a4                	ld	s1,80(s1)
    80002aa0:	02e48663          	beq	s1,a4,80002acc <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002aa4:	449c                	lw	a5,8(s1)
    80002aa6:	ff279ce3          	bne	a5,s2,80002a9e <bread+0x36>
    80002aaa:	44dc                	lw	a5,12(s1)
    80002aac:	ff3799e3          	bne	a5,s3,80002a9e <bread+0x36>
      b->refcnt++;
    80002ab0:	40bc                	lw	a5,64(s1)
    80002ab2:	2785                	addw	a5,a5,1
    80002ab4:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002ab6:	00013517          	auipc	a0,0x13
    80002aba:	e0250513          	add	a0,a0,-510 # 800158b8 <bcache>
    80002abe:	97afe0ef          	jal	80000c38 <release>
      acquiresleep(&b->lock);
    80002ac2:	01048513          	add	a0,s1,16
    80002ac6:	1a8010ef          	jal	80003c6e <acquiresleep>
      return b;
    80002aca:	a889                	j	80002b1c <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002acc:	0001b497          	auipc	s1,0x1b
    80002ad0:	09c4b483          	ld	s1,156(s1) # 8001db68 <bcache+0x82b0>
    80002ad4:	0001b797          	auipc	a5,0x1b
    80002ad8:	04c78793          	add	a5,a5,76 # 8001db20 <bcache+0x8268>
    80002adc:	00f48863          	beq	s1,a5,80002aec <bread+0x84>
    80002ae0:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002ae2:	40bc                	lw	a5,64(s1)
    80002ae4:	cb91                	beqz	a5,80002af8 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002ae6:	64a4                	ld	s1,72(s1)
    80002ae8:	fee49de3          	bne	s1,a4,80002ae2 <bread+0x7a>
  panic("bget: no buffers");
    80002aec:	00005517          	auipc	a0,0x5
    80002af0:	a9c50513          	add	a0,a0,-1380 # 80007588 <syscalls+0xf8>
    80002af4:	c6bfd0ef          	jal	8000075e <panic>
      b->dev = dev;
    80002af8:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002afc:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002b00:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002b04:	4785                	li	a5,1
    80002b06:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002b08:	00013517          	auipc	a0,0x13
    80002b0c:	db050513          	add	a0,a0,-592 # 800158b8 <bcache>
    80002b10:	928fe0ef          	jal	80000c38 <release>
      acquiresleep(&b->lock);
    80002b14:	01048513          	add	a0,s1,16
    80002b18:	156010ef          	jal	80003c6e <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002b1c:	409c                	lw	a5,0(s1)
    80002b1e:	cb89                	beqz	a5,80002b30 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002b20:	8526                	mv	a0,s1
    80002b22:	70a2                	ld	ra,40(sp)
    80002b24:	7402                	ld	s0,32(sp)
    80002b26:	64e2                	ld	s1,24(sp)
    80002b28:	6942                	ld	s2,16(sp)
    80002b2a:	69a2                	ld	s3,8(sp)
    80002b2c:	6145                	add	sp,sp,48
    80002b2e:	8082                	ret
    virtio_disk_rw(b, 0);
    80002b30:	4581                	li	a1,0
    80002b32:	8526                	mv	a0,s1
    80002b34:	077020ef          	jal	800053aa <virtio_disk_rw>
    b->valid = 1;
    80002b38:	4785                	li	a5,1
    80002b3a:	c09c                	sw	a5,0(s1)
  return b;
    80002b3c:	b7d5                	j	80002b20 <bread+0xb8>

0000000080002b3e <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002b3e:	1101                	add	sp,sp,-32
    80002b40:	ec06                	sd	ra,24(sp)
    80002b42:	e822                	sd	s0,16(sp)
    80002b44:	e426                	sd	s1,8(sp)
    80002b46:	1000                	add	s0,sp,32
    80002b48:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002b4a:	0541                	add	a0,a0,16
    80002b4c:	1a0010ef          	jal	80003cec <holdingsleep>
    80002b50:	c911                	beqz	a0,80002b64 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002b52:	4585                	li	a1,1
    80002b54:	8526                	mv	a0,s1
    80002b56:	055020ef          	jal	800053aa <virtio_disk_rw>
}
    80002b5a:	60e2                	ld	ra,24(sp)
    80002b5c:	6442                	ld	s0,16(sp)
    80002b5e:	64a2                	ld	s1,8(sp)
    80002b60:	6105                	add	sp,sp,32
    80002b62:	8082                	ret
    panic("bwrite");
    80002b64:	00005517          	auipc	a0,0x5
    80002b68:	a3c50513          	add	a0,a0,-1476 # 800075a0 <syscalls+0x110>
    80002b6c:	bf3fd0ef          	jal	8000075e <panic>

0000000080002b70 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002b70:	1101                	add	sp,sp,-32
    80002b72:	ec06                	sd	ra,24(sp)
    80002b74:	e822                	sd	s0,16(sp)
    80002b76:	e426                	sd	s1,8(sp)
    80002b78:	e04a                	sd	s2,0(sp)
    80002b7a:	1000                	add	s0,sp,32
    80002b7c:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002b7e:	01050913          	add	s2,a0,16
    80002b82:	854a                	mv	a0,s2
    80002b84:	168010ef          	jal	80003cec <holdingsleep>
    80002b88:	c135                	beqz	a0,80002bec <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80002b8a:	854a                	mv	a0,s2
    80002b8c:	128010ef          	jal	80003cb4 <releasesleep>

  acquire(&bcache.lock);
    80002b90:	00013517          	auipc	a0,0x13
    80002b94:	d2850513          	add	a0,a0,-728 # 800158b8 <bcache>
    80002b98:	808fe0ef          	jal	80000ba0 <acquire>
  b->refcnt--;
    80002b9c:	40bc                	lw	a5,64(s1)
    80002b9e:	37fd                	addw	a5,a5,-1
    80002ba0:	0007871b          	sext.w	a4,a5
    80002ba4:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002ba6:	e71d                	bnez	a4,80002bd4 <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002ba8:	68b8                	ld	a4,80(s1)
    80002baa:	64bc                	ld	a5,72(s1)
    80002bac:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002bae:	68b8                	ld	a4,80(s1)
    80002bb0:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002bb2:	0001b797          	auipc	a5,0x1b
    80002bb6:	d0678793          	add	a5,a5,-762 # 8001d8b8 <bcache+0x8000>
    80002bba:	2b87b703          	ld	a4,696(a5)
    80002bbe:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002bc0:	0001b717          	auipc	a4,0x1b
    80002bc4:	f6070713          	add	a4,a4,-160 # 8001db20 <bcache+0x8268>
    80002bc8:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002bca:	2b87b703          	ld	a4,696(a5)
    80002bce:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002bd0:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002bd4:	00013517          	auipc	a0,0x13
    80002bd8:	ce450513          	add	a0,a0,-796 # 800158b8 <bcache>
    80002bdc:	85cfe0ef          	jal	80000c38 <release>
}
    80002be0:	60e2                	ld	ra,24(sp)
    80002be2:	6442                	ld	s0,16(sp)
    80002be4:	64a2                	ld	s1,8(sp)
    80002be6:	6902                	ld	s2,0(sp)
    80002be8:	6105                	add	sp,sp,32
    80002bea:	8082                	ret
    panic("brelse");
    80002bec:	00005517          	auipc	a0,0x5
    80002bf0:	9bc50513          	add	a0,a0,-1604 # 800075a8 <syscalls+0x118>
    80002bf4:	b6bfd0ef          	jal	8000075e <panic>

0000000080002bf8 <bpin>:

void
bpin(struct buf *b) {
    80002bf8:	1101                	add	sp,sp,-32
    80002bfa:	ec06                	sd	ra,24(sp)
    80002bfc:	e822                	sd	s0,16(sp)
    80002bfe:	e426                	sd	s1,8(sp)
    80002c00:	1000                	add	s0,sp,32
    80002c02:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002c04:	00013517          	auipc	a0,0x13
    80002c08:	cb450513          	add	a0,a0,-844 # 800158b8 <bcache>
    80002c0c:	f95fd0ef          	jal	80000ba0 <acquire>
  b->refcnt++;
    80002c10:	40bc                	lw	a5,64(s1)
    80002c12:	2785                	addw	a5,a5,1
    80002c14:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002c16:	00013517          	auipc	a0,0x13
    80002c1a:	ca250513          	add	a0,a0,-862 # 800158b8 <bcache>
    80002c1e:	81afe0ef          	jal	80000c38 <release>
}
    80002c22:	60e2                	ld	ra,24(sp)
    80002c24:	6442                	ld	s0,16(sp)
    80002c26:	64a2                	ld	s1,8(sp)
    80002c28:	6105                	add	sp,sp,32
    80002c2a:	8082                	ret

0000000080002c2c <bunpin>:

void
bunpin(struct buf *b) {
    80002c2c:	1101                	add	sp,sp,-32
    80002c2e:	ec06                	sd	ra,24(sp)
    80002c30:	e822                	sd	s0,16(sp)
    80002c32:	e426                	sd	s1,8(sp)
    80002c34:	1000                	add	s0,sp,32
    80002c36:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002c38:	00013517          	auipc	a0,0x13
    80002c3c:	c8050513          	add	a0,a0,-896 # 800158b8 <bcache>
    80002c40:	f61fd0ef          	jal	80000ba0 <acquire>
  b->refcnt--;
    80002c44:	40bc                	lw	a5,64(s1)
    80002c46:	37fd                	addw	a5,a5,-1
    80002c48:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002c4a:	00013517          	auipc	a0,0x13
    80002c4e:	c6e50513          	add	a0,a0,-914 # 800158b8 <bcache>
    80002c52:	fe7fd0ef          	jal	80000c38 <release>
}
    80002c56:	60e2                	ld	ra,24(sp)
    80002c58:	6442                	ld	s0,16(sp)
    80002c5a:	64a2                	ld	s1,8(sp)
    80002c5c:	6105                	add	sp,sp,32
    80002c5e:	8082                	ret

0000000080002c60 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002c60:	1101                	add	sp,sp,-32
    80002c62:	ec06                	sd	ra,24(sp)
    80002c64:	e822                	sd	s0,16(sp)
    80002c66:	e426                	sd	s1,8(sp)
    80002c68:	e04a                	sd	s2,0(sp)
    80002c6a:	1000                	add	s0,sp,32
    80002c6c:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002c6e:	00d5d59b          	srlw	a1,a1,0xd
    80002c72:	0001b797          	auipc	a5,0x1b
    80002c76:	3227a783          	lw	a5,802(a5) # 8001df94 <sb+0x1c>
    80002c7a:	9dbd                	addw	a1,a1,a5
    80002c7c:	dedff0ef          	jal	80002a68 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002c80:	0074f713          	and	a4,s1,7
    80002c84:	4785                	li	a5,1
    80002c86:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80002c8a:	14ce                	sll	s1,s1,0x33
    80002c8c:	90d9                	srl	s1,s1,0x36
    80002c8e:	00950733          	add	a4,a0,s1
    80002c92:	05874703          	lbu	a4,88(a4)
    80002c96:	00e7f6b3          	and	a3,a5,a4
    80002c9a:	c29d                	beqz	a3,80002cc0 <bfree+0x60>
    80002c9c:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80002c9e:	94aa                	add	s1,s1,a0
    80002ca0:	fff7c793          	not	a5,a5
    80002ca4:	8f7d                	and	a4,a4,a5
    80002ca6:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002caa:	6bf000ef          	jal	80003b68 <log_write>
  brelse(bp);
    80002cae:	854a                	mv	a0,s2
    80002cb0:	ec1ff0ef          	jal	80002b70 <brelse>
}
    80002cb4:	60e2                	ld	ra,24(sp)
    80002cb6:	6442                	ld	s0,16(sp)
    80002cb8:	64a2                	ld	s1,8(sp)
    80002cba:	6902                	ld	s2,0(sp)
    80002cbc:	6105                	add	sp,sp,32
    80002cbe:	8082                	ret
    panic("freeing free block");
    80002cc0:	00005517          	auipc	a0,0x5
    80002cc4:	8f050513          	add	a0,a0,-1808 # 800075b0 <syscalls+0x120>
    80002cc8:	a97fd0ef          	jal	8000075e <panic>

0000000080002ccc <balloc>:
{
    80002ccc:	711d                	add	sp,sp,-96
    80002cce:	ec86                	sd	ra,88(sp)
    80002cd0:	e8a2                	sd	s0,80(sp)
    80002cd2:	e4a6                	sd	s1,72(sp)
    80002cd4:	e0ca                	sd	s2,64(sp)
    80002cd6:	fc4e                	sd	s3,56(sp)
    80002cd8:	f852                	sd	s4,48(sp)
    80002cda:	f456                	sd	s5,40(sp)
    80002cdc:	f05a                	sd	s6,32(sp)
    80002cde:	ec5e                	sd	s7,24(sp)
    80002ce0:	e862                	sd	s8,16(sp)
    80002ce2:	e466                	sd	s9,8(sp)
    80002ce4:	1080                	add	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80002ce6:	0001b797          	auipc	a5,0x1b
    80002cea:	2967a783          	lw	a5,662(a5) # 8001df7c <sb+0x4>
    80002cee:	cff1                	beqz	a5,80002dca <balloc+0xfe>
    80002cf0:	8baa                	mv	s7,a0
    80002cf2:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002cf4:	0001bb17          	auipc	s6,0x1b
    80002cf8:	284b0b13          	add	s6,s6,644 # 8001df78 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002cfc:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80002cfe:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002d00:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80002d02:	6c89                	lui	s9,0x2
    80002d04:	a0b5                	j	80002d70 <balloc+0xa4>
        bp->data[bi/8] |= m;  // Mark block in use.
    80002d06:	97ca                	add	a5,a5,s2
    80002d08:	8e55                	or	a2,a2,a3
    80002d0a:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002d0e:	854a                	mv	a0,s2
    80002d10:	659000ef          	jal	80003b68 <log_write>
        brelse(bp);
    80002d14:	854a                	mv	a0,s2
    80002d16:	e5bff0ef          	jal	80002b70 <brelse>
  bp = bread(dev, bno);
    80002d1a:	85a6                	mv	a1,s1
    80002d1c:	855e                	mv	a0,s7
    80002d1e:	d4bff0ef          	jal	80002a68 <bread>
    80002d22:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002d24:	40000613          	li	a2,1024
    80002d28:	4581                	li	a1,0
    80002d2a:	05850513          	add	a0,a0,88
    80002d2e:	f47fd0ef          	jal	80000c74 <memset>
  log_write(bp);
    80002d32:	854a                	mv	a0,s2
    80002d34:	635000ef          	jal	80003b68 <log_write>
  brelse(bp);
    80002d38:	854a                	mv	a0,s2
    80002d3a:	e37ff0ef          	jal	80002b70 <brelse>
}
    80002d3e:	8526                	mv	a0,s1
    80002d40:	60e6                	ld	ra,88(sp)
    80002d42:	6446                	ld	s0,80(sp)
    80002d44:	64a6                	ld	s1,72(sp)
    80002d46:	6906                	ld	s2,64(sp)
    80002d48:	79e2                	ld	s3,56(sp)
    80002d4a:	7a42                	ld	s4,48(sp)
    80002d4c:	7aa2                	ld	s5,40(sp)
    80002d4e:	7b02                	ld	s6,32(sp)
    80002d50:	6be2                	ld	s7,24(sp)
    80002d52:	6c42                	ld	s8,16(sp)
    80002d54:	6ca2                	ld	s9,8(sp)
    80002d56:	6125                	add	sp,sp,96
    80002d58:	8082                	ret
    brelse(bp);
    80002d5a:	854a                	mv	a0,s2
    80002d5c:	e15ff0ef          	jal	80002b70 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80002d60:	015c87bb          	addw	a5,s9,s5
    80002d64:	00078a9b          	sext.w	s5,a5
    80002d68:	004b2703          	lw	a4,4(s6)
    80002d6c:	04eaff63          	bgeu	s5,a4,80002dca <balloc+0xfe>
    bp = bread(dev, BBLOCK(b, sb));
    80002d70:	41fad79b          	sraw	a5,s5,0x1f
    80002d74:	0137d79b          	srlw	a5,a5,0x13
    80002d78:	015787bb          	addw	a5,a5,s5
    80002d7c:	40d7d79b          	sraw	a5,a5,0xd
    80002d80:	01cb2583          	lw	a1,28(s6)
    80002d84:	9dbd                	addw	a1,a1,a5
    80002d86:	855e                	mv	a0,s7
    80002d88:	ce1ff0ef          	jal	80002a68 <bread>
    80002d8c:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002d8e:	004b2503          	lw	a0,4(s6)
    80002d92:	000a849b          	sext.w	s1,s5
    80002d96:	8762                	mv	a4,s8
    80002d98:	fca4f1e3          	bgeu	s1,a0,80002d5a <balloc+0x8e>
      m = 1 << (bi % 8);
    80002d9c:	00777693          	and	a3,a4,7
    80002da0:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80002da4:	41f7579b          	sraw	a5,a4,0x1f
    80002da8:	01d7d79b          	srlw	a5,a5,0x1d
    80002dac:	9fb9                	addw	a5,a5,a4
    80002dae:	4037d79b          	sraw	a5,a5,0x3
    80002db2:	00f90633          	add	a2,s2,a5
    80002db6:	05864603          	lbu	a2,88(a2)
    80002dba:	00c6f5b3          	and	a1,a3,a2
    80002dbe:	d5a1                	beqz	a1,80002d06 <balloc+0x3a>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002dc0:	2705                	addw	a4,a4,1
    80002dc2:	2485                	addw	s1,s1,1
    80002dc4:	fd471ae3          	bne	a4,s4,80002d98 <balloc+0xcc>
    80002dc8:	bf49                	j	80002d5a <balloc+0x8e>
  printf("balloc: out of blocks\n");
    80002dca:	00004517          	auipc	a0,0x4
    80002dce:	7fe50513          	add	a0,a0,2046 # 800075c8 <syscalls+0x138>
    80002dd2:	eccfd0ef          	jal	8000049e <printf>
  return 0;
    80002dd6:	4481                	li	s1,0
    80002dd8:	b79d                	j	80002d3e <balloc+0x72>

0000000080002dda <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80002dda:	7179                	add	sp,sp,-48
    80002ddc:	f406                	sd	ra,40(sp)
    80002dde:	f022                	sd	s0,32(sp)
    80002de0:	ec26                	sd	s1,24(sp)
    80002de2:	e84a                	sd	s2,16(sp)
    80002de4:	e44e                	sd	s3,8(sp)
    80002de6:	e052                	sd	s4,0(sp)
    80002de8:	1800                	add	s0,sp,48
    80002dea:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80002dec:	47ad                	li	a5,11
    80002dee:	02b7e663          	bltu	a5,a1,80002e1a <bmap+0x40>
    if((addr = ip->addrs[bn]) == 0){
    80002df2:	02059793          	sll	a5,a1,0x20
    80002df6:	01e7d593          	srl	a1,a5,0x1e
    80002dfa:	00b504b3          	add	s1,a0,a1
    80002dfe:	0504a903          	lw	s2,80(s1)
    80002e02:	06091663          	bnez	s2,80002e6e <bmap+0x94>
      addr = balloc(ip->dev);
    80002e06:	4108                	lw	a0,0(a0)
    80002e08:	ec5ff0ef          	jal	80002ccc <balloc>
    80002e0c:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80002e10:	04090f63          	beqz	s2,80002e6e <bmap+0x94>
        return 0;
      ip->addrs[bn] = addr;
    80002e14:	0524a823          	sw	s2,80(s1)
    80002e18:	a899                	j	80002e6e <bmap+0x94>
    }
    return addr;
  }
  bn -= NDIRECT;
    80002e1a:	ff45849b          	addw	s1,a1,-12
    80002e1e:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80002e22:	0ff00793          	li	a5,255
    80002e26:	06e7eb63          	bltu	a5,a4,80002e9c <bmap+0xc2>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80002e2a:	08052903          	lw	s2,128(a0)
    80002e2e:	00091b63          	bnez	s2,80002e44 <bmap+0x6a>
      addr = balloc(ip->dev);
    80002e32:	4108                	lw	a0,0(a0)
    80002e34:	e99ff0ef          	jal	80002ccc <balloc>
    80002e38:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80002e3c:	02090963          	beqz	s2,80002e6e <bmap+0x94>
        return 0;
      ip->addrs[NDIRECT] = addr;
    80002e40:	0929a023          	sw	s2,128(s3)
    }
    bp = bread(ip->dev, addr);
    80002e44:	85ca                	mv	a1,s2
    80002e46:	0009a503          	lw	a0,0(s3)
    80002e4a:	c1fff0ef          	jal	80002a68 <bread>
    80002e4e:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80002e50:	05850793          	add	a5,a0,88
    if((addr = a[bn]) == 0){
    80002e54:	02049713          	sll	a4,s1,0x20
    80002e58:	01e75593          	srl	a1,a4,0x1e
    80002e5c:	00b784b3          	add	s1,a5,a1
    80002e60:	0004a903          	lw	s2,0(s1)
    80002e64:	00090e63          	beqz	s2,80002e80 <bmap+0xa6>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80002e68:	8552                	mv	a0,s4
    80002e6a:	d07ff0ef          	jal	80002b70 <brelse>
    return addr;
  }

  panic("bmap: out of range");
}
    80002e6e:	854a                	mv	a0,s2
    80002e70:	70a2                	ld	ra,40(sp)
    80002e72:	7402                	ld	s0,32(sp)
    80002e74:	64e2                	ld	s1,24(sp)
    80002e76:	6942                	ld	s2,16(sp)
    80002e78:	69a2                	ld	s3,8(sp)
    80002e7a:	6a02                	ld	s4,0(sp)
    80002e7c:	6145                	add	sp,sp,48
    80002e7e:	8082                	ret
      addr = balloc(ip->dev);
    80002e80:	0009a503          	lw	a0,0(s3)
    80002e84:	e49ff0ef          	jal	80002ccc <balloc>
    80002e88:	0005091b          	sext.w	s2,a0
      if(addr){
    80002e8c:	fc090ee3          	beqz	s2,80002e68 <bmap+0x8e>
        a[bn] = addr;
    80002e90:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80002e94:	8552                	mv	a0,s4
    80002e96:	4d3000ef          	jal	80003b68 <log_write>
    80002e9a:	b7f9                	j	80002e68 <bmap+0x8e>
  panic("bmap: out of range");
    80002e9c:	00004517          	auipc	a0,0x4
    80002ea0:	74450513          	add	a0,a0,1860 # 800075e0 <syscalls+0x150>
    80002ea4:	8bbfd0ef          	jal	8000075e <panic>

0000000080002ea8 <iget>:
{
    80002ea8:	7179                	add	sp,sp,-48
    80002eaa:	f406                	sd	ra,40(sp)
    80002eac:	f022                	sd	s0,32(sp)
    80002eae:	ec26                	sd	s1,24(sp)
    80002eb0:	e84a                	sd	s2,16(sp)
    80002eb2:	e44e                	sd	s3,8(sp)
    80002eb4:	e052                	sd	s4,0(sp)
    80002eb6:	1800                	add	s0,sp,48
    80002eb8:	89aa                	mv	s3,a0
    80002eba:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80002ebc:	0001b517          	auipc	a0,0x1b
    80002ec0:	0dc50513          	add	a0,a0,220 # 8001df98 <itable>
    80002ec4:	cddfd0ef          	jal	80000ba0 <acquire>
  empty = 0;
    80002ec8:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80002eca:	0001b497          	auipc	s1,0x1b
    80002ece:	0e648493          	add	s1,s1,230 # 8001dfb0 <itable+0x18>
    80002ed2:	0001d697          	auipc	a3,0x1d
    80002ed6:	b6e68693          	add	a3,a3,-1170 # 8001fa40 <log>
    80002eda:	a039                	j	80002ee8 <iget+0x40>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80002edc:	02090963          	beqz	s2,80002f0e <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80002ee0:	08848493          	add	s1,s1,136
    80002ee4:	02d48863          	beq	s1,a3,80002f14 <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    80002ee8:	449c                	lw	a5,8(s1)
    80002eea:	fef059e3          	blez	a5,80002edc <iget+0x34>
    80002eee:	4098                	lw	a4,0(s1)
    80002ef0:	ff3716e3          	bne	a4,s3,80002edc <iget+0x34>
    80002ef4:	40d8                	lw	a4,4(s1)
    80002ef6:	ff4713e3          	bne	a4,s4,80002edc <iget+0x34>
      ip->ref++;
    80002efa:	2785                	addw	a5,a5,1
    80002efc:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80002efe:	0001b517          	auipc	a0,0x1b
    80002f02:	09a50513          	add	a0,a0,154 # 8001df98 <itable>
    80002f06:	d33fd0ef          	jal	80000c38 <release>
      return ip;
    80002f0a:	8926                	mv	s2,s1
    80002f0c:	a02d                	j	80002f36 <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80002f0e:	fbe9                	bnez	a5,80002ee0 <iget+0x38>
    80002f10:	8926                	mv	s2,s1
    80002f12:	b7f9                	j	80002ee0 <iget+0x38>
  if(empty == 0)
    80002f14:	02090a63          	beqz	s2,80002f48 <iget+0xa0>
  ip->dev = dev;
    80002f18:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80002f1c:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80002f20:	4785                	li	a5,1
    80002f22:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80002f26:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80002f2a:	0001b517          	auipc	a0,0x1b
    80002f2e:	06e50513          	add	a0,a0,110 # 8001df98 <itable>
    80002f32:	d07fd0ef          	jal	80000c38 <release>
}
    80002f36:	854a                	mv	a0,s2
    80002f38:	70a2                	ld	ra,40(sp)
    80002f3a:	7402                	ld	s0,32(sp)
    80002f3c:	64e2                	ld	s1,24(sp)
    80002f3e:	6942                	ld	s2,16(sp)
    80002f40:	69a2                	ld	s3,8(sp)
    80002f42:	6a02                	ld	s4,0(sp)
    80002f44:	6145                	add	sp,sp,48
    80002f46:	8082                	ret
    panic("iget: no inodes");
    80002f48:	00004517          	auipc	a0,0x4
    80002f4c:	6b050513          	add	a0,a0,1712 # 800075f8 <syscalls+0x168>
    80002f50:	80ffd0ef          	jal	8000075e <panic>

0000000080002f54 <fsinit>:
fsinit(int dev) {
    80002f54:	7179                	add	sp,sp,-48
    80002f56:	f406                	sd	ra,40(sp)
    80002f58:	f022                	sd	s0,32(sp)
    80002f5a:	ec26                	sd	s1,24(sp)
    80002f5c:	e84a                	sd	s2,16(sp)
    80002f5e:	e44e                	sd	s3,8(sp)
    80002f60:	1800                	add	s0,sp,48
    80002f62:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80002f64:	4585                	li	a1,1
    80002f66:	b03ff0ef          	jal	80002a68 <bread>
    80002f6a:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80002f6c:	0001b997          	auipc	s3,0x1b
    80002f70:	00c98993          	add	s3,s3,12 # 8001df78 <sb>
    80002f74:	02000613          	li	a2,32
    80002f78:	05850593          	add	a1,a0,88
    80002f7c:	854e                	mv	a0,s3
    80002f7e:	d53fd0ef          	jal	80000cd0 <memmove>
  brelse(bp);
    80002f82:	8526                	mv	a0,s1
    80002f84:	bedff0ef          	jal	80002b70 <brelse>
  if(sb.magic != FSMAGIC)
    80002f88:	0009a703          	lw	a4,0(s3)
    80002f8c:	102037b7          	lui	a5,0x10203
    80002f90:	04078793          	add	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80002f94:	02f71063          	bne	a4,a5,80002fb4 <fsinit+0x60>
  initlog(dev, &sb);
    80002f98:	0001b597          	auipc	a1,0x1b
    80002f9c:	fe058593          	add	a1,a1,-32 # 8001df78 <sb>
    80002fa0:	854a                	mv	a0,s2
    80002fa2:	1c5000ef          	jal	80003966 <initlog>
}
    80002fa6:	70a2                	ld	ra,40(sp)
    80002fa8:	7402                	ld	s0,32(sp)
    80002faa:	64e2                	ld	s1,24(sp)
    80002fac:	6942                	ld	s2,16(sp)
    80002fae:	69a2                	ld	s3,8(sp)
    80002fb0:	6145                	add	sp,sp,48
    80002fb2:	8082                	ret
    panic("invalid file system");
    80002fb4:	00004517          	auipc	a0,0x4
    80002fb8:	65450513          	add	a0,a0,1620 # 80007608 <syscalls+0x178>
    80002fbc:	fa2fd0ef          	jal	8000075e <panic>

0000000080002fc0 <iinit>:
{
    80002fc0:	7179                	add	sp,sp,-48
    80002fc2:	f406                	sd	ra,40(sp)
    80002fc4:	f022                	sd	s0,32(sp)
    80002fc6:	ec26                	sd	s1,24(sp)
    80002fc8:	e84a                	sd	s2,16(sp)
    80002fca:	e44e                	sd	s3,8(sp)
    80002fcc:	1800                	add	s0,sp,48
  initlock(&itable.lock, "itable");
    80002fce:	00004597          	auipc	a1,0x4
    80002fd2:	65258593          	add	a1,a1,1618 # 80007620 <syscalls+0x190>
    80002fd6:	0001b517          	auipc	a0,0x1b
    80002fda:	fc250513          	add	a0,a0,-62 # 8001df98 <itable>
    80002fde:	b43fd0ef          	jal	80000b20 <initlock>
  for(i = 0; i < NINODE; i++) {
    80002fe2:	0001b497          	auipc	s1,0x1b
    80002fe6:	fde48493          	add	s1,s1,-34 # 8001dfc0 <itable+0x28>
    80002fea:	0001d997          	auipc	s3,0x1d
    80002fee:	a6698993          	add	s3,s3,-1434 # 8001fa50 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80002ff2:	00004917          	auipc	s2,0x4
    80002ff6:	63690913          	add	s2,s2,1590 # 80007628 <syscalls+0x198>
    80002ffa:	85ca                	mv	a1,s2
    80002ffc:	8526                	mv	a0,s1
    80002ffe:	43b000ef          	jal	80003c38 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80003002:	08848493          	add	s1,s1,136
    80003006:	ff349ae3          	bne	s1,s3,80002ffa <iinit+0x3a>
}
    8000300a:	70a2                	ld	ra,40(sp)
    8000300c:	7402                	ld	s0,32(sp)
    8000300e:	64e2                	ld	s1,24(sp)
    80003010:	6942                	ld	s2,16(sp)
    80003012:	69a2                	ld	s3,8(sp)
    80003014:	6145                	add	sp,sp,48
    80003016:	8082                	ret

0000000080003018 <ialloc>:
{
    80003018:	7139                	add	sp,sp,-64
    8000301a:	fc06                	sd	ra,56(sp)
    8000301c:	f822                	sd	s0,48(sp)
    8000301e:	f426                	sd	s1,40(sp)
    80003020:	f04a                	sd	s2,32(sp)
    80003022:	ec4e                	sd	s3,24(sp)
    80003024:	e852                	sd	s4,16(sp)
    80003026:	e456                	sd	s5,8(sp)
    80003028:	e05a                	sd	s6,0(sp)
    8000302a:	0080                	add	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    8000302c:	0001b717          	auipc	a4,0x1b
    80003030:	f5872703          	lw	a4,-168(a4) # 8001df84 <sb+0xc>
    80003034:	4785                	li	a5,1
    80003036:	04e7f463          	bgeu	a5,a4,8000307e <ialloc+0x66>
    8000303a:	8aaa                	mv	s5,a0
    8000303c:	8b2e                	mv	s6,a1
    8000303e:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    80003040:	0001ba17          	auipc	s4,0x1b
    80003044:	f38a0a13          	add	s4,s4,-200 # 8001df78 <sb>
    80003048:	00495593          	srl	a1,s2,0x4
    8000304c:	018a2783          	lw	a5,24(s4)
    80003050:	9dbd                	addw	a1,a1,a5
    80003052:	8556                	mv	a0,s5
    80003054:	a15ff0ef          	jal	80002a68 <bread>
    80003058:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    8000305a:	05850993          	add	s3,a0,88
    8000305e:	00f97793          	and	a5,s2,15
    80003062:	079a                	sll	a5,a5,0x6
    80003064:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80003066:	00099783          	lh	a5,0(s3)
    8000306a:	cb9d                	beqz	a5,800030a0 <ialloc+0x88>
    brelse(bp);
    8000306c:	b05ff0ef          	jal	80002b70 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    80003070:	0905                	add	s2,s2,1
    80003072:	00ca2703          	lw	a4,12(s4)
    80003076:	0009079b          	sext.w	a5,s2
    8000307a:	fce7e7e3          	bltu	a5,a4,80003048 <ialloc+0x30>
  printf("ialloc: no inodes\n");
    8000307e:	00004517          	auipc	a0,0x4
    80003082:	5b250513          	add	a0,a0,1458 # 80007630 <syscalls+0x1a0>
    80003086:	c18fd0ef          	jal	8000049e <printf>
  return 0;
    8000308a:	4501                	li	a0,0
}
    8000308c:	70e2                	ld	ra,56(sp)
    8000308e:	7442                	ld	s0,48(sp)
    80003090:	74a2                	ld	s1,40(sp)
    80003092:	7902                	ld	s2,32(sp)
    80003094:	69e2                	ld	s3,24(sp)
    80003096:	6a42                	ld	s4,16(sp)
    80003098:	6aa2                	ld	s5,8(sp)
    8000309a:	6b02                	ld	s6,0(sp)
    8000309c:	6121                	add	sp,sp,64
    8000309e:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800030a0:	04000613          	li	a2,64
    800030a4:	4581                	li	a1,0
    800030a6:	854e                	mv	a0,s3
    800030a8:	bcdfd0ef          	jal	80000c74 <memset>
      dip->type = type;
    800030ac:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    800030b0:	8526                	mv	a0,s1
    800030b2:	2b7000ef          	jal	80003b68 <log_write>
      brelse(bp);
    800030b6:	8526                	mv	a0,s1
    800030b8:	ab9ff0ef          	jal	80002b70 <brelse>
      return iget(dev, inum);
    800030bc:	0009059b          	sext.w	a1,s2
    800030c0:	8556                	mv	a0,s5
    800030c2:	de7ff0ef          	jal	80002ea8 <iget>
    800030c6:	b7d9                	j	8000308c <ialloc+0x74>

00000000800030c8 <iupdate>:
{
    800030c8:	1101                	add	sp,sp,-32
    800030ca:	ec06                	sd	ra,24(sp)
    800030cc:	e822                	sd	s0,16(sp)
    800030ce:	e426                	sd	s1,8(sp)
    800030d0:	e04a                	sd	s2,0(sp)
    800030d2:	1000                	add	s0,sp,32
    800030d4:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800030d6:	415c                	lw	a5,4(a0)
    800030d8:	0047d79b          	srlw	a5,a5,0x4
    800030dc:	0001b597          	auipc	a1,0x1b
    800030e0:	eb45a583          	lw	a1,-332(a1) # 8001df90 <sb+0x18>
    800030e4:	9dbd                	addw	a1,a1,a5
    800030e6:	4108                	lw	a0,0(a0)
    800030e8:	981ff0ef          	jal	80002a68 <bread>
    800030ec:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    800030ee:	05850793          	add	a5,a0,88
    800030f2:	40d8                	lw	a4,4(s1)
    800030f4:	8b3d                	and	a4,a4,15
    800030f6:	071a                	sll	a4,a4,0x6
    800030f8:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800030fa:	04449703          	lh	a4,68(s1)
    800030fe:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003102:	04649703          	lh	a4,70(s1)
    80003106:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    8000310a:	04849703          	lh	a4,72(s1)
    8000310e:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003112:	04a49703          	lh	a4,74(s1)
    80003116:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    8000311a:	44f8                	lw	a4,76(s1)
    8000311c:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    8000311e:	03400613          	li	a2,52
    80003122:	05048593          	add	a1,s1,80
    80003126:	00c78513          	add	a0,a5,12
    8000312a:	ba7fd0ef          	jal	80000cd0 <memmove>
  log_write(bp);
    8000312e:	854a                	mv	a0,s2
    80003130:	239000ef          	jal	80003b68 <log_write>
  brelse(bp);
    80003134:	854a                	mv	a0,s2
    80003136:	a3bff0ef          	jal	80002b70 <brelse>
}
    8000313a:	60e2                	ld	ra,24(sp)
    8000313c:	6442                	ld	s0,16(sp)
    8000313e:	64a2                	ld	s1,8(sp)
    80003140:	6902                	ld	s2,0(sp)
    80003142:	6105                	add	sp,sp,32
    80003144:	8082                	ret

0000000080003146 <idup>:
{
    80003146:	1101                	add	sp,sp,-32
    80003148:	ec06                	sd	ra,24(sp)
    8000314a:	e822                	sd	s0,16(sp)
    8000314c:	e426                	sd	s1,8(sp)
    8000314e:	1000                	add	s0,sp,32
    80003150:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003152:	0001b517          	auipc	a0,0x1b
    80003156:	e4650513          	add	a0,a0,-442 # 8001df98 <itable>
    8000315a:	a47fd0ef          	jal	80000ba0 <acquire>
  ip->ref++;
    8000315e:	449c                	lw	a5,8(s1)
    80003160:	2785                	addw	a5,a5,1
    80003162:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003164:	0001b517          	auipc	a0,0x1b
    80003168:	e3450513          	add	a0,a0,-460 # 8001df98 <itable>
    8000316c:	acdfd0ef          	jal	80000c38 <release>
}
    80003170:	8526                	mv	a0,s1
    80003172:	60e2                	ld	ra,24(sp)
    80003174:	6442                	ld	s0,16(sp)
    80003176:	64a2                	ld	s1,8(sp)
    80003178:	6105                	add	sp,sp,32
    8000317a:	8082                	ret

000000008000317c <ilock>:
{
    8000317c:	1101                	add	sp,sp,-32
    8000317e:	ec06                	sd	ra,24(sp)
    80003180:	e822                	sd	s0,16(sp)
    80003182:	e426                	sd	s1,8(sp)
    80003184:	e04a                	sd	s2,0(sp)
    80003186:	1000                	add	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    80003188:	c105                	beqz	a0,800031a8 <ilock+0x2c>
    8000318a:	84aa                	mv	s1,a0
    8000318c:	451c                	lw	a5,8(a0)
    8000318e:	00f05d63          	blez	a5,800031a8 <ilock+0x2c>
  acquiresleep(&ip->lock);
    80003192:	0541                	add	a0,a0,16
    80003194:	2db000ef          	jal	80003c6e <acquiresleep>
  if(ip->valid == 0){
    80003198:	40bc                	lw	a5,64(s1)
    8000319a:	cf89                	beqz	a5,800031b4 <ilock+0x38>
}
    8000319c:	60e2                	ld	ra,24(sp)
    8000319e:	6442                	ld	s0,16(sp)
    800031a0:	64a2                	ld	s1,8(sp)
    800031a2:	6902                	ld	s2,0(sp)
    800031a4:	6105                	add	sp,sp,32
    800031a6:	8082                	ret
    panic("ilock");
    800031a8:	00004517          	auipc	a0,0x4
    800031ac:	4a050513          	add	a0,a0,1184 # 80007648 <syscalls+0x1b8>
    800031b0:	daefd0ef          	jal	8000075e <panic>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800031b4:	40dc                	lw	a5,4(s1)
    800031b6:	0047d79b          	srlw	a5,a5,0x4
    800031ba:	0001b597          	auipc	a1,0x1b
    800031be:	dd65a583          	lw	a1,-554(a1) # 8001df90 <sb+0x18>
    800031c2:	9dbd                	addw	a1,a1,a5
    800031c4:	4088                	lw	a0,0(s1)
    800031c6:	8a3ff0ef          	jal	80002a68 <bread>
    800031ca:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    800031cc:	05850593          	add	a1,a0,88
    800031d0:	40dc                	lw	a5,4(s1)
    800031d2:	8bbd                	and	a5,a5,15
    800031d4:	079a                	sll	a5,a5,0x6
    800031d6:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800031d8:	00059783          	lh	a5,0(a1)
    800031dc:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800031e0:	00259783          	lh	a5,2(a1)
    800031e4:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800031e8:	00459783          	lh	a5,4(a1)
    800031ec:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800031f0:	00659783          	lh	a5,6(a1)
    800031f4:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800031f8:	459c                	lw	a5,8(a1)
    800031fa:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800031fc:	03400613          	li	a2,52
    80003200:	05b1                	add	a1,a1,12
    80003202:	05048513          	add	a0,s1,80
    80003206:	acbfd0ef          	jal	80000cd0 <memmove>
    brelse(bp);
    8000320a:	854a                	mv	a0,s2
    8000320c:	965ff0ef          	jal	80002b70 <brelse>
    ip->valid = 1;
    80003210:	4785                	li	a5,1
    80003212:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    80003214:	04449783          	lh	a5,68(s1)
    80003218:	f3d1                	bnez	a5,8000319c <ilock+0x20>
      panic("ilock: no type");
    8000321a:	00004517          	auipc	a0,0x4
    8000321e:	43650513          	add	a0,a0,1078 # 80007650 <syscalls+0x1c0>
    80003222:	d3cfd0ef          	jal	8000075e <panic>

0000000080003226 <iunlock>:
{
    80003226:	1101                	add	sp,sp,-32
    80003228:	ec06                	sd	ra,24(sp)
    8000322a:	e822                	sd	s0,16(sp)
    8000322c:	e426                	sd	s1,8(sp)
    8000322e:	e04a                	sd	s2,0(sp)
    80003230:	1000                	add	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003232:	c505                	beqz	a0,8000325a <iunlock+0x34>
    80003234:	84aa                	mv	s1,a0
    80003236:	01050913          	add	s2,a0,16
    8000323a:	854a                	mv	a0,s2
    8000323c:	2b1000ef          	jal	80003cec <holdingsleep>
    80003240:	cd09                	beqz	a0,8000325a <iunlock+0x34>
    80003242:	449c                	lw	a5,8(s1)
    80003244:	00f05b63          	blez	a5,8000325a <iunlock+0x34>
  releasesleep(&ip->lock);
    80003248:	854a                	mv	a0,s2
    8000324a:	26b000ef          	jal	80003cb4 <releasesleep>
}
    8000324e:	60e2                	ld	ra,24(sp)
    80003250:	6442                	ld	s0,16(sp)
    80003252:	64a2                	ld	s1,8(sp)
    80003254:	6902                	ld	s2,0(sp)
    80003256:	6105                	add	sp,sp,32
    80003258:	8082                	ret
    panic("iunlock");
    8000325a:	00004517          	auipc	a0,0x4
    8000325e:	40650513          	add	a0,a0,1030 # 80007660 <syscalls+0x1d0>
    80003262:	cfcfd0ef          	jal	8000075e <panic>

0000000080003266 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003266:	7179                	add	sp,sp,-48
    80003268:	f406                	sd	ra,40(sp)
    8000326a:	f022                	sd	s0,32(sp)
    8000326c:	ec26                	sd	s1,24(sp)
    8000326e:	e84a                	sd	s2,16(sp)
    80003270:	e44e                	sd	s3,8(sp)
    80003272:	e052                	sd	s4,0(sp)
    80003274:	1800                	add	s0,sp,48
    80003276:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003278:	05050493          	add	s1,a0,80
    8000327c:	08050913          	add	s2,a0,128
    80003280:	a021                	j	80003288 <itrunc+0x22>
    80003282:	0491                	add	s1,s1,4
    80003284:	01248b63          	beq	s1,s2,8000329a <itrunc+0x34>
    if(ip->addrs[i]){
    80003288:	408c                	lw	a1,0(s1)
    8000328a:	dde5                	beqz	a1,80003282 <itrunc+0x1c>
      bfree(ip->dev, ip->addrs[i]);
    8000328c:	0009a503          	lw	a0,0(s3)
    80003290:	9d1ff0ef          	jal	80002c60 <bfree>
      ip->addrs[i] = 0;
    80003294:	0004a023          	sw	zero,0(s1)
    80003298:	b7ed                	j	80003282 <itrunc+0x1c>
    }
  }

  if(ip->addrs[NDIRECT]){
    8000329a:	0809a583          	lw	a1,128(s3)
    8000329e:	ed91                	bnez	a1,800032ba <itrunc+0x54>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800032a0:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    800032a4:	854e                	mv	a0,s3
    800032a6:	e23ff0ef          	jal	800030c8 <iupdate>
}
    800032aa:	70a2                	ld	ra,40(sp)
    800032ac:	7402                	ld	s0,32(sp)
    800032ae:	64e2                	ld	s1,24(sp)
    800032b0:	6942                	ld	s2,16(sp)
    800032b2:	69a2                	ld	s3,8(sp)
    800032b4:	6a02                	ld	s4,0(sp)
    800032b6:	6145                	add	sp,sp,48
    800032b8:	8082                	ret
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    800032ba:	0009a503          	lw	a0,0(s3)
    800032be:	faaff0ef          	jal	80002a68 <bread>
    800032c2:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    800032c4:	05850493          	add	s1,a0,88
    800032c8:	45850913          	add	s2,a0,1112
    800032cc:	a021                	j	800032d4 <itrunc+0x6e>
    800032ce:	0491                	add	s1,s1,4
    800032d0:	01248963          	beq	s1,s2,800032e2 <itrunc+0x7c>
      if(a[j])
    800032d4:	408c                	lw	a1,0(s1)
    800032d6:	dde5                	beqz	a1,800032ce <itrunc+0x68>
        bfree(ip->dev, a[j]);
    800032d8:	0009a503          	lw	a0,0(s3)
    800032dc:	985ff0ef          	jal	80002c60 <bfree>
    800032e0:	b7fd                	j	800032ce <itrunc+0x68>
    brelse(bp);
    800032e2:	8552                	mv	a0,s4
    800032e4:	88dff0ef          	jal	80002b70 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    800032e8:	0809a583          	lw	a1,128(s3)
    800032ec:	0009a503          	lw	a0,0(s3)
    800032f0:	971ff0ef          	jal	80002c60 <bfree>
    ip->addrs[NDIRECT] = 0;
    800032f4:	0809a023          	sw	zero,128(s3)
    800032f8:	b765                	j	800032a0 <itrunc+0x3a>

00000000800032fa <iput>:
{
    800032fa:	1101                	add	sp,sp,-32
    800032fc:	ec06                	sd	ra,24(sp)
    800032fe:	e822                	sd	s0,16(sp)
    80003300:	e426                	sd	s1,8(sp)
    80003302:	e04a                	sd	s2,0(sp)
    80003304:	1000                	add	s0,sp,32
    80003306:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003308:	0001b517          	auipc	a0,0x1b
    8000330c:	c9050513          	add	a0,a0,-880 # 8001df98 <itable>
    80003310:	891fd0ef          	jal	80000ba0 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003314:	4498                	lw	a4,8(s1)
    80003316:	4785                	li	a5,1
    80003318:	02f70163          	beq	a4,a5,8000333a <iput+0x40>
  ip->ref--;
    8000331c:	449c                	lw	a5,8(s1)
    8000331e:	37fd                	addw	a5,a5,-1
    80003320:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003322:	0001b517          	auipc	a0,0x1b
    80003326:	c7650513          	add	a0,a0,-906 # 8001df98 <itable>
    8000332a:	90ffd0ef          	jal	80000c38 <release>
}
    8000332e:	60e2                	ld	ra,24(sp)
    80003330:	6442                	ld	s0,16(sp)
    80003332:	64a2                	ld	s1,8(sp)
    80003334:	6902                	ld	s2,0(sp)
    80003336:	6105                	add	sp,sp,32
    80003338:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    8000333a:	40bc                	lw	a5,64(s1)
    8000333c:	d3e5                	beqz	a5,8000331c <iput+0x22>
    8000333e:	04a49783          	lh	a5,74(s1)
    80003342:	ffe9                	bnez	a5,8000331c <iput+0x22>
    acquiresleep(&ip->lock);
    80003344:	01048913          	add	s2,s1,16
    80003348:	854a                	mv	a0,s2
    8000334a:	125000ef          	jal	80003c6e <acquiresleep>
    release(&itable.lock);
    8000334e:	0001b517          	auipc	a0,0x1b
    80003352:	c4a50513          	add	a0,a0,-950 # 8001df98 <itable>
    80003356:	8e3fd0ef          	jal	80000c38 <release>
    itrunc(ip);
    8000335a:	8526                	mv	a0,s1
    8000335c:	f0bff0ef          	jal	80003266 <itrunc>
    ip->type = 0;
    80003360:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80003364:	8526                	mv	a0,s1
    80003366:	d63ff0ef          	jal	800030c8 <iupdate>
    ip->valid = 0;
    8000336a:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    8000336e:	854a                	mv	a0,s2
    80003370:	145000ef          	jal	80003cb4 <releasesleep>
    acquire(&itable.lock);
    80003374:	0001b517          	auipc	a0,0x1b
    80003378:	c2450513          	add	a0,a0,-988 # 8001df98 <itable>
    8000337c:	825fd0ef          	jal	80000ba0 <acquire>
    80003380:	bf71                	j	8000331c <iput+0x22>

0000000080003382 <iunlockput>:
{
    80003382:	1101                	add	sp,sp,-32
    80003384:	ec06                	sd	ra,24(sp)
    80003386:	e822                	sd	s0,16(sp)
    80003388:	e426                	sd	s1,8(sp)
    8000338a:	1000                	add	s0,sp,32
    8000338c:	84aa                	mv	s1,a0
  iunlock(ip);
    8000338e:	e99ff0ef          	jal	80003226 <iunlock>
  iput(ip);
    80003392:	8526                	mv	a0,s1
    80003394:	f67ff0ef          	jal	800032fa <iput>
}
    80003398:	60e2                	ld	ra,24(sp)
    8000339a:	6442                	ld	s0,16(sp)
    8000339c:	64a2                	ld	s1,8(sp)
    8000339e:	6105                	add	sp,sp,32
    800033a0:	8082                	ret

00000000800033a2 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    800033a2:	1141                	add	sp,sp,-16
    800033a4:	e422                	sd	s0,8(sp)
    800033a6:	0800                	add	s0,sp,16
  st->dev = ip->dev;
    800033a8:	411c                	lw	a5,0(a0)
    800033aa:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    800033ac:	415c                	lw	a5,4(a0)
    800033ae:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    800033b0:	04451783          	lh	a5,68(a0)
    800033b4:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    800033b8:	04a51783          	lh	a5,74(a0)
    800033bc:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    800033c0:	04c56783          	lwu	a5,76(a0)
    800033c4:	e99c                	sd	a5,16(a1)
}
    800033c6:	6422                	ld	s0,8(sp)
    800033c8:	0141                	add	sp,sp,16
    800033ca:	8082                	ret

00000000800033cc <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    800033cc:	457c                	lw	a5,76(a0)
    800033ce:	0cd7ef63          	bltu	a5,a3,800034ac <readi+0xe0>
{
    800033d2:	7159                	add	sp,sp,-112
    800033d4:	f486                	sd	ra,104(sp)
    800033d6:	f0a2                	sd	s0,96(sp)
    800033d8:	eca6                	sd	s1,88(sp)
    800033da:	e8ca                	sd	s2,80(sp)
    800033dc:	e4ce                	sd	s3,72(sp)
    800033de:	e0d2                	sd	s4,64(sp)
    800033e0:	fc56                	sd	s5,56(sp)
    800033e2:	f85a                	sd	s6,48(sp)
    800033e4:	f45e                	sd	s7,40(sp)
    800033e6:	f062                	sd	s8,32(sp)
    800033e8:	ec66                	sd	s9,24(sp)
    800033ea:	e86a                	sd	s10,16(sp)
    800033ec:	e46e                	sd	s11,8(sp)
    800033ee:	1880                	add	s0,sp,112
    800033f0:	8b2a                	mv	s6,a0
    800033f2:	8bae                	mv	s7,a1
    800033f4:	8a32                	mv	s4,a2
    800033f6:	84b6                	mv	s1,a3
    800033f8:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    800033fa:	9f35                	addw	a4,a4,a3
    return 0;
    800033fc:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    800033fe:	08d76663          	bltu	a4,a3,8000348a <readi+0xbe>
  if(off + n > ip->size)
    80003402:	00e7f463          	bgeu	a5,a4,8000340a <readi+0x3e>
    n = ip->size - off;
    80003406:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    8000340a:	080a8f63          	beqz	s5,800034a8 <readi+0xdc>
    8000340e:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003410:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003414:	5c7d                	li	s8,-1
    80003416:	a80d                	j	80003448 <readi+0x7c>
    80003418:	020d1d93          	sll	s11,s10,0x20
    8000341c:	020ddd93          	srl	s11,s11,0x20
    80003420:	05890613          	add	a2,s2,88
    80003424:	86ee                	mv	a3,s11
    80003426:	963a                	add	a2,a2,a4
    80003428:	85d2                	mv	a1,s4
    8000342a:	855e                	mv	a0,s7
    8000342c:	d2dfe0ef          	jal	80002158 <either_copyout>
    80003430:	05850763          	beq	a0,s8,8000347e <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003434:	854a                	mv	a0,s2
    80003436:	f3aff0ef          	jal	80002b70 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    8000343a:	013d09bb          	addw	s3,s10,s3
    8000343e:	009d04bb          	addw	s1,s10,s1
    80003442:	9a6e                	add	s4,s4,s11
    80003444:	0559f163          	bgeu	s3,s5,80003486 <readi+0xba>
    uint addr = bmap(ip, off/BSIZE);
    80003448:	00a4d59b          	srlw	a1,s1,0xa
    8000344c:	855a                	mv	a0,s6
    8000344e:	98dff0ef          	jal	80002dda <bmap>
    80003452:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    80003456:	c985                	beqz	a1,80003486 <readi+0xba>
    bp = bread(ip->dev, addr);
    80003458:	000b2503          	lw	a0,0(s6)
    8000345c:	e0cff0ef          	jal	80002a68 <bread>
    80003460:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003462:	3ff4f713          	and	a4,s1,1023
    80003466:	40ec87bb          	subw	a5,s9,a4
    8000346a:	413a86bb          	subw	a3,s5,s3
    8000346e:	8d3e                	mv	s10,a5
    80003470:	2781                	sext.w	a5,a5
    80003472:	0006861b          	sext.w	a2,a3
    80003476:	faf671e3          	bgeu	a2,a5,80003418 <readi+0x4c>
    8000347a:	8d36                	mv	s10,a3
    8000347c:	bf71                	j	80003418 <readi+0x4c>
      brelse(bp);
    8000347e:	854a                	mv	a0,s2
    80003480:	ef0ff0ef          	jal	80002b70 <brelse>
      tot = -1;
    80003484:	59fd                	li	s3,-1
  }
  return tot;
    80003486:	0009851b          	sext.w	a0,s3
}
    8000348a:	70a6                	ld	ra,104(sp)
    8000348c:	7406                	ld	s0,96(sp)
    8000348e:	64e6                	ld	s1,88(sp)
    80003490:	6946                	ld	s2,80(sp)
    80003492:	69a6                	ld	s3,72(sp)
    80003494:	6a06                	ld	s4,64(sp)
    80003496:	7ae2                	ld	s5,56(sp)
    80003498:	7b42                	ld	s6,48(sp)
    8000349a:	7ba2                	ld	s7,40(sp)
    8000349c:	7c02                	ld	s8,32(sp)
    8000349e:	6ce2                	ld	s9,24(sp)
    800034a0:	6d42                	ld	s10,16(sp)
    800034a2:	6da2                	ld	s11,8(sp)
    800034a4:	6165                	add	sp,sp,112
    800034a6:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800034a8:	89d6                	mv	s3,s5
    800034aa:	bff1                	j	80003486 <readi+0xba>
    return 0;
    800034ac:	4501                	li	a0,0
}
    800034ae:	8082                	ret

00000000800034b0 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    800034b0:	457c                	lw	a5,76(a0)
    800034b2:	0ed7ea63          	bltu	a5,a3,800035a6 <writei+0xf6>
{
    800034b6:	7159                	add	sp,sp,-112
    800034b8:	f486                	sd	ra,104(sp)
    800034ba:	f0a2                	sd	s0,96(sp)
    800034bc:	eca6                	sd	s1,88(sp)
    800034be:	e8ca                	sd	s2,80(sp)
    800034c0:	e4ce                	sd	s3,72(sp)
    800034c2:	e0d2                	sd	s4,64(sp)
    800034c4:	fc56                	sd	s5,56(sp)
    800034c6:	f85a                	sd	s6,48(sp)
    800034c8:	f45e                	sd	s7,40(sp)
    800034ca:	f062                	sd	s8,32(sp)
    800034cc:	ec66                	sd	s9,24(sp)
    800034ce:	e86a                	sd	s10,16(sp)
    800034d0:	e46e                	sd	s11,8(sp)
    800034d2:	1880                	add	s0,sp,112
    800034d4:	8aaa                	mv	s5,a0
    800034d6:	8bae                	mv	s7,a1
    800034d8:	8a32                	mv	s4,a2
    800034da:	8936                	mv	s2,a3
    800034dc:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    800034de:	00e687bb          	addw	a5,a3,a4
    800034e2:	0cd7e463          	bltu	a5,a3,800035aa <writei+0xfa>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    800034e6:	00043737          	lui	a4,0x43
    800034ea:	0cf76263          	bltu	a4,a5,800035ae <writei+0xfe>
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800034ee:	0a0b0a63          	beqz	s6,800035a2 <writei+0xf2>
    800034f2:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800034f4:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    800034f8:	5c7d                	li	s8,-1
    800034fa:	a825                	j	80003532 <writei+0x82>
    800034fc:	020d1d93          	sll	s11,s10,0x20
    80003500:	020ddd93          	srl	s11,s11,0x20
    80003504:	05848513          	add	a0,s1,88
    80003508:	86ee                	mv	a3,s11
    8000350a:	8652                	mv	a2,s4
    8000350c:	85de                	mv	a1,s7
    8000350e:	953a                	add	a0,a0,a4
    80003510:	c93fe0ef          	jal	800021a2 <either_copyin>
    80003514:	05850a63          	beq	a0,s8,80003568 <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003518:	8526                	mv	a0,s1
    8000351a:	64e000ef          	jal	80003b68 <log_write>
    brelse(bp);
    8000351e:	8526                	mv	a0,s1
    80003520:	e50ff0ef          	jal	80002b70 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003524:	013d09bb          	addw	s3,s10,s3
    80003528:	012d093b          	addw	s2,s10,s2
    8000352c:	9a6e                	add	s4,s4,s11
    8000352e:	0569f063          	bgeu	s3,s6,8000356e <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    80003532:	00a9559b          	srlw	a1,s2,0xa
    80003536:	8556                	mv	a0,s5
    80003538:	8a3ff0ef          	jal	80002dda <bmap>
    8000353c:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    80003540:	c59d                	beqz	a1,8000356e <writei+0xbe>
    bp = bread(ip->dev, addr);
    80003542:	000aa503          	lw	a0,0(s5)
    80003546:	d22ff0ef          	jal	80002a68 <bread>
    8000354a:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    8000354c:	3ff97713          	and	a4,s2,1023
    80003550:	40ec87bb          	subw	a5,s9,a4
    80003554:	413b06bb          	subw	a3,s6,s3
    80003558:	8d3e                	mv	s10,a5
    8000355a:	2781                	sext.w	a5,a5
    8000355c:	0006861b          	sext.w	a2,a3
    80003560:	f8f67ee3          	bgeu	a2,a5,800034fc <writei+0x4c>
    80003564:	8d36                	mv	s10,a3
    80003566:	bf59                	j	800034fc <writei+0x4c>
      brelse(bp);
    80003568:	8526                	mv	a0,s1
    8000356a:	e06ff0ef          	jal	80002b70 <brelse>
  }

  if(off > ip->size)
    8000356e:	04caa783          	lw	a5,76(s5)
    80003572:	0127f463          	bgeu	a5,s2,8000357a <writei+0xca>
    ip->size = off;
    80003576:	052aa623          	sw	s2,76(s5)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    8000357a:	8556                	mv	a0,s5
    8000357c:	b4dff0ef          	jal	800030c8 <iupdate>

  return tot;
    80003580:	0009851b          	sext.w	a0,s3
}
    80003584:	70a6                	ld	ra,104(sp)
    80003586:	7406                	ld	s0,96(sp)
    80003588:	64e6                	ld	s1,88(sp)
    8000358a:	6946                	ld	s2,80(sp)
    8000358c:	69a6                	ld	s3,72(sp)
    8000358e:	6a06                	ld	s4,64(sp)
    80003590:	7ae2                	ld	s5,56(sp)
    80003592:	7b42                	ld	s6,48(sp)
    80003594:	7ba2                	ld	s7,40(sp)
    80003596:	7c02                	ld	s8,32(sp)
    80003598:	6ce2                	ld	s9,24(sp)
    8000359a:	6d42                	ld	s10,16(sp)
    8000359c:	6da2                	ld	s11,8(sp)
    8000359e:	6165                	add	sp,sp,112
    800035a0:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800035a2:	89da                	mv	s3,s6
    800035a4:	bfd9                	j	8000357a <writei+0xca>
    return -1;
    800035a6:	557d                	li	a0,-1
}
    800035a8:	8082                	ret
    return -1;
    800035aa:	557d                	li	a0,-1
    800035ac:	bfe1                	j	80003584 <writei+0xd4>
    return -1;
    800035ae:	557d                	li	a0,-1
    800035b0:	bfd1                	j	80003584 <writei+0xd4>

00000000800035b2 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    800035b2:	1141                	add	sp,sp,-16
    800035b4:	e406                	sd	ra,8(sp)
    800035b6:	e022                	sd	s0,0(sp)
    800035b8:	0800                	add	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    800035ba:	4639                	li	a2,14
    800035bc:	f84fd0ef          	jal	80000d40 <strncmp>
}
    800035c0:	60a2                	ld	ra,8(sp)
    800035c2:	6402                	ld	s0,0(sp)
    800035c4:	0141                	add	sp,sp,16
    800035c6:	8082                	ret

00000000800035c8 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    800035c8:	7139                	add	sp,sp,-64
    800035ca:	fc06                	sd	ra,56(sp)
    800035cc:	f822                	sd	s0,48(sp)
    800035ce:	f426                	sd	s1,40(sp)
    800035d0:	f04a                	sd	s2,32(sp)
    800035d2:	ec4e                	sd	s3,24(sp)
    800035d4:	e852                	sd	s4,16(sp)
    800035d6:	0080                	add	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    800035d8:	04451703          	lh	a4,68(a0)
    800035dc:	4785                	li	a5,1
    800035de:	00f71a63          	bne	a4,a5,800035f2 <dirlookup+0x2a>
    800035e2:	892a                	mv	s2,a0
    800035e4:	89ae                	mv	s3,a1
    800035e6:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    800035e8:	457c                	lw	a5,76(a0)
    800035ea:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    800035ec:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    800035ee:	e39d                	bnez	a5,80003614 <dirlookup+0x4c>
    800035f0:	a095                	j	80003654 <dirlookup+0x8c>
    panic("dirlookup not DIR");
    800035f2:	00004517          	auipc	a0,0x4
    800035f6:	07650513          	add	a0,a0,118 # 80007668 <syscalls+0x1d8>
    800035fa:	964fd0ef          	jal	8000075e <panic>
      panic("dirlookup read");
    800035fe:	00004517          	auipc	a0,0x4
    80003602:	08250513          	add	a0,a0,130 # 80007680 <syscalls+0x1f0>
    80003606:	958fd0ef          	jal	8000075e <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    8000360a:	24c1                	addw	s1,s1,16
    8000360c:	04c92783          	lw	a5,76(s2)
    80003610:	04f4f163          	bgeu	s1,a5,80003652 <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003614:	4741                	li	a4,16
    80003616:	86a6                	mv	a3,s1
    80003618:	fc040613          	add	a2,s0,-64
    8000361c:	4581                	li	a1,0
    8000361e:	854a                	mv	a0,s2
    80003620:	dadff0ef          	jal	800033cc <readi>
    80003624:	47c1                	li	a5,16
    80003626:	fcf51ce3          	bne	a0,a5,800035fe <dirlookup+0x36>
    if(de.inum == 0)
    8000362a:	fc045783          	lhu	a5,-64(s0)
    8000362e:	dff1                	beqz	a5,8000360a <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    80003630:	fc240593          	add	a1,s0,-62
    80003634:	854e                	mv	a0,s3
    80003636:	f7dff0ef          	jal	800035b2 <namecmp>
    8000363a:	f961                	bnez	a0,8000360a <dirlookup+0x42>
      if(poff)
    8000363c:	000a0463          	beqz	s4,80003644 <dirlookup+0x7c>
        *poff = off;
    80003640:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80003644:	fc045583          	lhu	a1,-64(s0)
    80003648:	00092503          	lw	a0,0(s2)
    8000364c:	85dff0ef          	jal	80002ea8 <iget>
    80003650:	a011                	j	80003654 <dirlookup+0x8c>
  return 0;
    80003652:	4501                	li	a0,0
}
    80003654:	70e2                	ld	ra,56(sp)
    80003656:	7442                	ld	s0,48(sp)
    80003658:	74a2                	ld	s1,40(sp)
    8000365a:	7902                	ld	s2,32(sp)
    8000365c:	69e2                	ld	s3,24(sp)
    8000365e:	6a42                	ld	s4,16(sp)
    80003660:	6121                	add	sp,sp,64
    80003662:	8082                	ret

0000000080003664 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003664:	711d                	add	sp,sp,-96
    80003666:	ec86                	sd	ra,88(sp)
    80003668:	e8a2                	sd	s0,80(sp)
    8000366a:	e4a6                	sd	s1,72(sp)
    8000366c:	e0ca                	sd	s2,64(sp)
    8000366e:	fc4e                	sd	s3,56(sp)
    80003670:	f852                	sd	s4,48(sp)
    80003672:	f456                	sd	s5,40(sp)
    80003674:	f05a                	sd	s6,32(sp)
    80003676:	ec5e                	sd	s7,24(sp)
    80003678:	e862                	sd	s8,16(sp)
    8000367a:	e466                	sd	s9,8(sp)
    8000367c:	1080                	add	s0,sp,96
    8000367e:	84aa                	mv	s1,a0
    80003680:	8b2e                	mv	s6,a1
    80003682:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003684:	00054703          	lbu	a4,0(a0)
    80003688:	02f00793          	li	a5,47
    8000368c:	00f70e63          	beq	a4,a5,800036a8 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003690:	9a0fe0ef          	jal	80001830 <myproc>
    80003694:	15053503          	ld	a0,336(a0)
    80003698:	aafff0ef          	jal	80003146 <idup>
    8000369c:	8a2a                	mv	s4,a0
  while(*path == '/')
    8000369e:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    800036a2:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    800036a4:	4b85                	li	s7,1
    800036a6:	a871                	j	80003742 <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    800036a8:	4585                	li	a1,1
    800036aa:	4505                	li	a0,1
    800036ac:	ffcff0ef          	jal	80002ea8 <iget>
    800036b0:	8a2a                	mv	s4,a0
    800036b2:	b7f5                	j	8000369e <namex+0x3a>
      iunlockput(ip);
    800036b4:	8552                	mv	a0,s4
    800036b6:	ccdff0ef          	jal	80003382 <iunlockput>
      return 0;
    800036ba:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    800036bc:	8552                	mv	a0,s4
    800036be:	60e6                	ld	ra,88(sp)
    800036c0:	6446                	ld	s0,80(sp)
    800036c2:	64a6                	ld	s1,72(sp)
    800036c4:	6906                	ld	s2,64(sp)
    800036c6:	79e2                	ld	s3,56(sp)
    800036c8:	7a42                	ld	s4,48(sp)
    800036ca:	7aa2                	ld	s5,40(sp)
    800036cc:	7b02                	ld	s6,32(sp)
    800036ce:	6be2                	ld	s7,24(sp)
    800036d0:	6c42                	ld	s8,16(sp)
    800036d2:	6ca2                	ld	s9,8(sp)
    800036d4:	6125                	add	sp,sp,96
    800036d6:	8082                	ret
      iunlock(ip);
    800036d8:	8552                	mv	a0,s4
    800036da:	b4dff0ef          	jal	80003226 <iunlock>
      return ip;
    800036de:	bff9                	j	800036bc <namex+0x58>
      iunlockput(ip);
    800036e0:	8552                	mv	a0,s4
    800036e2:	ca1ff0ef          	jal	80003382 <iunlockput>
      return 0;
    800036e6:	8a4e                	mv	s4,s3
    800036e8:	bfd1                	j	800036bc <namex+0x58>
  len = path - s;
    800036ea:	40998633          	sub	a2,s3,s1
    800036ee:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    800036f2:	099c5063          	bge	s8,s9,80003772 <namex+0x10e>
    memmove(name, s, DIRSIZ);
    800036f6:	4639                	li	a2,14
    800036f8:	85a6                	mv	a1,s1
    800036fa:	8556                	mv	a0,s5
    800036fc:	dd4fd0ef          	jal	80000cd0 <memmove>
    80003700:	84ce                	mv	s1,s3
  while(*path == '/')
    80003702:	0004c783          	lbu	a5,0(s1)
    80003706:	01279763          	bne	a5,s2,80003714 <namex+0xb0>
    path++;
    8000370a:	0485                	add	s1,s1,1
  while(*path == '/')
    8000370c:	0004c783          	lbu	a5,0(s1)
    80003710:	ff278de3          	beq	a5,s2,8000370a <namex+0xa6>
    ilock(ip);
    80003714:	8552                	mv	a0,s4
    80003716:	a67ff0ef          	jal	8000317c <ilock>
    if(ip->type != T_DIR){
    8000371a:	044a1783          	lh	a5,68(s4)
    8000371e:	f9779be3          	bne	a5,s7,800036b4 <namex+0x50>
    if(nameiparent && *path == '\0'){
    80003722:	000b0563          	beqz	s6,8000372c <namex+0xc8>
    80003726:	0004c783          	lbu	a5,0(s1)
    8000372a:	d7dd                	beqz	a5,800036d8 <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    8000372c:	4601                	li	a2,0
    8000372e:	85d6                	mv	a1,s5
    80003730:	8552                	mv	a0,s4
    80003732:	e97ff0ef          	jal	800035c8 <dirlookup>
    80003736:	89aa                	mv	s3,a0
    80003738:	d545                	beqz	a0,800036e0 <namex+0x7c>
    iunlockput(ip);
    8000373a:	8552                	mv	a0,s4
    8000373c:	c47ff0ef          	jal	80003382 <iunlockput>
    ip = next;
    80003740:	8a4e                	mv	s4,s3
  while(*path == '/')
    80003742:	0004c783          	lbu	a5,0(s1)
    80003746:	01279763          	bne	a5,s2,80003754 <namex+0xf0>
    path++;
    8000374a:	0485                	add	s1,s1,1
  while(*path == '/')
    8000374c:	0004c783          	lbu	a5,0(s1)
    80003750:	ff278de3          	beq	a5,s2,8000374a <namex+0xe6>
  if(*path == 0)
    80003754:	cb8d                	beqz	a5,80003786 <namex+0x122>
  while(*path != '/' && *path != 0)
    80003756:	0004c783          	lbu	a5,0(s1)
    8000375a:	89a6                	mv	s3,s1
  len = path - s;
    8000375c:	4c81                	li	s9,0
    8000375e:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80003760:	01278963          	beq	a5,s2,80003772 <namex+0x10e>
    80003764:	d3d9                	beqz	a5,800036ea <namex+0x86>
    path++;
    80003766:	0985                	add	s3,s3,1
  while(*path != '/' && *path != 0)
    80003768:	0009c783          	lbu	a5,0(s3)
    8000376c:	ff279ce3          	bne	a5,s2,80003764 <namex+0x100>
    80003770:	bfad                	j	800036ea <namex+0x86>
    memmove(name, s, len);
    80003772:	2601                	sext.w	a2,a2
    80003774:	85a6                	mv	a1,s1
    80003776:	8556                	mv	a0,s5
    80003778:	d58fd0ef          	jal	80000cd0 <memmove>
    name[len] = 0;
    8000377c:	9cd6                	add	s9,s9,s5
    8000377e:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80003782:	84ce                	mv	s1,s3
    80003784:	bfbd                	j	80003702 <namex+0x9e>
  if(nameiparent){
    80003786:	f20b0be3          	beqz	s6,800036bc <namex+0x58>
    iput(ip);
    8000378a:	8552                	mv	a0,s4
    8000378c:	b6fff0ef          	jal	800032fa <iput>
    return 0;
    80003790:	4a01                	li	s4,0
    80003792:	b72d                	j	800036bc <namex+0x58>

0000000080003794 <dirlink>:
{
    80003794:	7139                	add	sp,sp,-64
    80003796:	fc06                	sd	ra,56(sp)
    80003798:	f822                	sd	s0,48(sp)
    8000379a:	f426                	sd	s1,40(sp)
    8000379c:	f04a                	sd	s2,32(sp)
    8000379e:	ec4e                	sd	s3,24(sp)
    800037a0:	e852                	sd	s4,16(sp)
    800037a2:	0080                	add	s0,sp,64
    800037a4:	892a                	mv	s2,a0
    800037a6:	8a2e                	mv	s4,a1
    800037a8:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    800037aa:	4601                	li	a2,0
    800037ac:	e1dff0ef          	jal	800035c8 <dirlookup>
    800037b0:	e52d                	bnez	a0,8000381a <dirlink+0x86>
  for(off = 0; off < dp->size; off += sizeof(de)){
    800037b2:	04c92483          	lw	s1,76(s2)
    800037b6:	c48d                	beqz	s1,800037e0 <dirlink+0x4c>
    800037b8:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800037ba:	4741                	li	a4,16
    800037bc:	86a6                	mv	a3,s1
    800037be:	fc040613          	add	a2,s0,-64
    800037c2:	4581                	li	a1,0
    800037c4:	854a                	mv	a0,s2
    800037c6:	c07ff0ef          	jal	800033cc <readi>
    800037ca:	47c1                	li	a5,16
    800037cc:	04f51b63          	bne	a0,a5,80003822 <dirlink+0x8e>
    if(de.inum == 0)
    800037d0:	fc045783          	lhu	a5,-64(s0)
    800037d4:	c791                	beqz	a5,800037e0 <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    800037d6:	24c1                	addw	s1,s1,16
    800037d8:	04c92783          	lw	a5,76(s2)
    800037dc:	fcf4efe3          	bltu	s1,a5,800037ba <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    800037e0:	4639                	li	a2,14
    800037e2:	85d2                	mv	a1,s4
    800037e4:	fc240513          	add	a0,s0,-62
    800037e8:	d94fd0ef          	jal	80000d7c <strncpy>
  de.inum = inum;
    800037ec:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800037f0:	4741                	li	a4,16
    800037f2:	86a6                	mv	a3,s1
    800037f4:	fc040613          	add	a2,s0,-64
    800037f8:	4581                	li	a1,0
    800037fa:	854a                	mv	a0,s2
    800037fc:	cb5ff0ef          	jal	800034b0 <writei>
    80003800:	1541                	add	a0,a0,-16
    80003802:	00a03533          	snez	a0,a0
    80003806:	40a00533          	neg	a0,a0
}
    8000380a:	70e2                	ld	ra,56(sp)
    8000380c:	7442                	ld	s0,48(sp)
    8000380e:	74a2                	ld	s1,40(sp)
    80003810:	7902                	ld	s2,32(sp)
    80003812:	69e2                	ld	s3,24(sp)
    80003814:	6a42                	ld	s4,16(sp)
    80003816:	6121                	add	sp,sp,64
    80003818:	8082                	ret
    iput(ip);
    8000381a:	ae1ff0ef          	jal	800032fa <iput>
    return -1;
    8000381e:	557d                	li	a0,-1
    80003820:	b7ed                	j	8000380a <dirlink+0x76>
      panic("dirlink read");
    80003822:	00004517          	auipc	a0,0x4
    80003826:	e6e50513          	add	a0,a0,-402 # 80007690 <syscalls+0x200>
    8000382a:	f35fc0ef          	jal	8000075e <panic>

000000008000382e <namei>:

struct inode*
namei(char *path)
{
    8000382e:	1101                	add	sp,sp,-32
    80003830:	ec06                	sd	ra,24(sp)
    80003832:	e822                	sd	s0,16(sp)
    80003834:	1000                	add	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003836:	fe040613          	add	a2,s0,-32
    8000383a:	4581                	li	a1,0
    8000383c:	e29ff0ef          	jal	80003664 <namex>
}
    80003840:	60e2                	ld	ra,24(sp)
    80003842:	6442                	ld	s0,16(sp)
    80003844:	6105                	add	sp,sp,32
    80003846:	8082                	ret

0000000080003848 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003848:	1141                	add	sp,sp,-16
    8000384a:	e406                	sd	ra,8(sp)
    8000384c:	e022                	sd	s0,0(sp)
    8000384e:	0800                	add	s0,sp,16
    80003850:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003852:	4585                	li	a1,1
    80003854:	e11ff0ef          	jal	80003664 <namex>
}
    80003858:	60a2                	ld	ra,8(sp)
    8000385a:	6402                	ld	s0,0(sp)
    8000385c:	0141                	add	sp,sp,16
    8000385e:	8082                	ret

0000000080003860 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003860:	1101                	add	sp,sp,-32
    80003862:	ec06                	sd	ra,24(sp)
    80003864:	e822                	sd	s0,16(sp)
    80003866:	e426                	sd	s1,8(sp)
    80003868:	e04a                	sd	s2,0(sp)
    8000386a:	1000                	add	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    8000386c:	0001c917          	auipc	s2,0x1c
    80003870:	1d490913          	add	s2,s2,468 # 8001fa40 <log>
    80003874:	01892583          	lw	a1,24(s2)
    80003878:	02892503          	lw	a0,40(s2)
    8000387c:	9ecff0ef          	jal	80002a68 <bread>
    80003880:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003882:	02c92603          	lw	a2,44(s2)
    80003886:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003888:	00c05f63          	blez	a2,800038a6 <write_head+0x46>
    8000388c:	0001c717          	auipc	a4,0x1c
    80003890:	1e470713          	add	a4,a4,484 # 8001fa70 <log+0x30>
    80003894:	87aa                	mv	a5,a0
    80003896:	060a                	sll	a2,a2,0x2
    80003898:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    8000389a:	4314                	lw	a3,0(a4)
    8000389c:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    8000389e:	0711                	add	a4,a4,4
    800038a0:	0791                	add	a5,a5,4
    800038a2:	fec79ce3          	bne	a5,a2,8000389a <write_head+0x3a>
  }
  bwrite(buf);
    800038a6:	8526                	mv	a0,s1
    800038a8:	a96ff0ef          	jal	80002b3e <bwrite>
  brelse(buf);
    800038ac:	8526                	mv	a0,s1
    800038ae:	ac2ff0ef          	jal	80002b70 <brelse>
}
    800038b2:	60e2                	ld	ra,24(sp)
    800038b4:	6442                	ld	s0,16(sp)
    800038b6:	64a2                	ld	s1,8(sp)
    800038b8:	6902                	ld	s2,0(sp)
    800038ba:	6105                	add	sp,sp,32
    800038bc:	8082                	ret

00000000800038be <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    800038be:	0001c797          	auipc	a5,0x1c
    800038c2:	1ae7a783          	lw	a5,430(a5) # 8001fa6c <log+0x2c>
    800038c6:	08f05f63          	blez	a5,80003964 <install_trans+0xa6>
{
    800038ca:	7139                	add	sp,sp,-64
    800038cc:	fc06                	sd	ra,56(sp)
    800038ce:	f822                	sd	s0,48(sp)
    800038d0:	f426                	sd	s1,40(sp)
    800038d2:	f04a                	sd	s2,32(sp)
    800038d4:	ec4e                	sd	s3,24(sp)
    800038d6:	e852                	sd	s4,16(sp)
    800038d8:	e456                	sd	s5,8(sp)
    800038da:	e05a                	sd	s6,0(sp)
    800038dc:	0080                	add	s0,sp,64
    800038de:	8b2a                	mv	s6,a0
    800038e0:	0001ca97          	auipc	s5,0x1c
    800038e4:	190a8a93          	add	s5,s5,400 # 8001fa70 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    800038e8:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    800038ea:	0001c997          	auipc	s3,0x1c
    800038ee:	15698993          	add	s3,s3,342 # 8001fa40 <log>
    800038f2:	a829                	j	8000390c <install_trans+0x4e>
    brelse(lbuf);
    800038f4:	854a                	mv	a0,s2
    800038f6:	a7aff0ef          	jal	80002b70 <brelse>
    brelse(dbuf);
    800038fa:	8526                	mv	a0,s1
    800038fc:	a74ff0ef          	jal	80002b70 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003900:	2a05                	addw	s4,s4,1
    80003902:	0a91                	add	s5,s5,4
    80003904:	02c9a783          	lw	a5,44(s3)
    80003908:	04fa5463          	bge	s4,a5,80003950 <install_trans+0x92>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    8000390c:	0189a583          	lw	a1,24(s3)
    80003910:	014585bb          	addw	a1,a1,s4
    80003914:	2585                	addw	a1,a1,1
    80003916:	0289a503          	lw	a0,40(s3)
    8000391a:	94eff0ef          	jal	80002a68 <bread>
    8000391e:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003920:	000aa583          	lw	a1,0(s5)
    80003924:	0289a503          	lw	a0,40(s3)
    80003928:	940ff0ef          	jal	80002a68 <bread>
    8000392c:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    8000392e:	40000613          	li	a2,1024
    80003932:	05890593          	add	a1,s2,88
    80003936:	05850513          	add	a0,a0,88
    8000393a:	b96fd0ef          	jal	80000cd0 <memmove>
    bwrite(dbuf);  // write dst to disk
    8000393e:	8526                	mv	a0,s1
    80003940:	9feff0ef          	jal	80002b3e <bwrite>
    if(recovering == 0)
    80003944:	fa0b18e3          	bnez	s6,800038f4 <install_trans+0x36>
      bunpin(dbuf);
    80003948:	8526                	mv	a0,s1
    8000394a:	ae2ff0ef          	jal	80002c2c <bunpin>
    8000394e:	b75d                	j	800038f4 <install_trans+0x36>
}
    80003950:	70e2                	ld	ra,56(sp)
    80003952:	7442                	ld	s0,48(sp)
    80003954:	74a2                	ld	s1,40(sp)
    80003956:	7902                	ld	s2,32(sp)
    80003958:	69e2                	ld	s3,24(sp)
    8000395a:	6a42                	ld	s4,16(sp)
    8000395c:	6aa2                	ld	s5,8(sp)
    8000395e:	6b02                	ld	s6,0(sp)
    80003960:	6121                	add	sp,sp,64
    80003962:	8082                	ret
    80003964:	8082                	ret

0000000080003966 <initlog>:
{
    80003966:	7179                	add	sp,sp,-48
    80003968:	f406                	sd	ra,40(sp)
    8000396a:	f022                	sd	s0,32(sp)
    8000396c:	ec26                	sd	s1,24(sp)
    8000396e:	e84a                	sd	s2,16(sp)
    80003970:	e44e                	sd	s3,8(sp)
    80003972:	1800                	add	s0,sp,48
    80003974:	892a                	mv	s2,a0
    80003976:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003978:	0001c497          	auipc	s1,0x1c
    8000397c:	0c848493          	add	s1,s1,200 # 8001fa40 <log>
    80003980:	00004597          	auipc	a1,0x4
    80003984:	d2058593          	add	a1,a1,-736 # 800076a0 <syscalls+0x210>
    80003988:	8526                	mv	a0,s1
    8000398a:	996fd0ef          	jal	80000b20 <initlock>
  log.start = sb->logstart;
    8000398e:	0149a583          	lw	a1,20(s3)
    80003992:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    80003994:	0109a783          	lw	a5,16(s3)
    80003998:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    8000399a:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    8000399e:	854a                	mv	a0,s2
    800039a0:	8c8ff0ef          	jal	80002a68 <bread>
  log.lh.n = lh->n;
    800039a4:	4d30                	lw	a2,88(a0)
    800039a6:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    800039a8:	00c05f63          	blez	a2,800039c6 <initlog+0x60>
    800039ac:	87aa                	mv	a5,a0
    800039ae:	0001c717          	auipc	a4,0x1c
    800039b2:	0c270713          	add	a4,a4,194 # 8001fa70 <log+0x30>
    800039b6:	060a                	sll	a2,a2,0x2
    800039b8:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    800039ba:	4ff4                	lw	a3,92(a5)
    800039bc:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    800039be:	0791                	add	a5,a5,4
    800039c0:	0711                	add	a4,a4,4
    800039c2:	fec79ce3          	bne	a5,a2,800039ba <initlog+0x54>
  brelse(buf);
    800039c6:	9aaff0ef          	jal	80002b70 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    800039ca:	4505                	li	a0,1
    800039cc:	ef3ff0ef          	jal	800038be <install_trans>
  log.lh.n = 0;
    800039d0:	0001c797          	auipc	a5,0x1c
    800039d4:	0807ae23          	sw	zero,156(a5) # 8001fa6c <log+0x2c>
  write_head(); // clear the log
    800039d8:	e89ff0ef          	jal	80003860 <write_head>
}
    800039dc:	70a2                	ld	ra,40(sp)
    800039de:	7402                	ld	s0,32(sp)
    800039e0:	64e2                	ld	s1,24(sp)
    800039e2:	6942                	ld	s2,16(sp)
    800039e4:	69a2                	ld	s3,8(sp)
    800039e6:	6145                	add	sp,sp,48
    800039e8:	8082                	ret

00000000800039ea <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    800039ea:	1101                	add	sp,sp,-32
    800039ec:	ec06                	sd	ra,24(sp)
    800039ee:	e822                	sd	s0,16(sp)
    800039f0:	e426                	sd	s1,8(sp)
    800039f2:	e04a                	sd	s2,0(sp)
    800039f4:	1000                	add	s0,sp,32
  acquire(&log.lock);
    800039f6:	0001c517          	auipc	a0,0x1c
    800039fa:	04a50513          	add	a0,a0,74 # 8001fa40 <log>
    800039fe:	9a2fd0ef          	jal	80000ba0 <acquire>
  while(1){
    if(log.committing){
    80003a02:	0001c497          	auipc	s1,0x1c
    80003a06:	03e48493          	add	s1,s1,62 # 8001fa40 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80003a0a:	4979                	li	s2,30
    80003a0c:	a029                	j	80003a16 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003a0e:	85a6                	mv	a1,s1
    80003a10:	8526                	mv	a0,s1
    80003a12:	beafe0ef          	jal	80001dfc <sleep>
    if(log.committing){
    80003a16:	50dc                	lw	a5,36(s1)
    80003a18:	fbfd                	bnez	a5,80003a0e <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80003a1a:	5098                	lw	a4,32(s1)
    80003a1c:	2705                	addw	a4,a4,1
    80003a1e:	0027179b          	sllw	a5,a4,0x2
    80003a22:	9fb9                	addw	a5,a5,a4
    80003a24:	0017979b          	sllw	a5,a5,0x1
    80003a28:	54d4                	lw	a3,44(s1)
    80003a2a:	9fb5                	addw	a5,a5,a3
    80003a2c:	00f95763          	bge	s2,a5,80003a3a <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003a30:	85a6                	mv	a1,s1
    80003a32:	8526                	mv	a0,s1
    80003a34:	bc8fe0ef          	jal	80001dfc <sleep>
    80003a38:	bff9                	j	80003a16 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003a3a:	0001c517          	auipc	a0,0x1c
    80003a3e:	00650513          	add	a0,a0,6 # 8001fa40 <log>
    80003a42:	d118                	sw	a4,32(a0)
      release(&log.lock);
    80003a44:	9f4fd0ef          	jal	80000c38 <release>
      break;
    }
  }
}
    80003a48:	60e2                	ld	ra,24(sp)
    80003a4a:	6442                	ld	s0,16(sp)
    80003a4c:	64a2                	ld	s1,8(sp)
    80003a4e:	6902                	ld	s2,0(sp)
    80003a50:	6105                	add	sp,sp,32
    80003a52:	8082                	ret

0000000080003a54 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003a54:	7139                	add	sp,sp,-64
    80003a56:	fc06                	sd	ra,56(sp)
    80003a58:	f822                	sd	s0,48(sp)
    80003a5a:	f426                	sd	s1,40(sp)
    80003a5c:	f04a                	sd	s2,32(sp)
    80003a5e:	ec4e                	sd	s3,24(sp)
    80003a60:	e852                	sd	s4,16(sp)
    80003a62:	e456                	sd	s5,8(sp)
    80003a64:	0080                	add	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003a66:	0001c497          	auipc	s1,0x1c
    80003a6a:	fda48493          	add	s1,s1,-38 # 8001fa40 <log>
    80003a6e:	8526                	mv	a0,s1
    80003a70:	930fd0ef          	jal	80000ba0 <acquire>
  log.outstanding -= 1;
    80003a74:	509c                	lw	a5,32(s1)
    80003a76:	37fd                	addw	a5,a5,-1
    80003a78:	0007891b          	sext.w	s2,a5
    80003a7c:	d09c                	sw	a5,32(s1)
  if(log.committing)
    80003a7e:	50dc                	lw	a5,36(s1)
    80003a80:	ef9d                	bnez	a5,80003abe <end_op+0x6a>
    panic("log.committing");
  if(log.outstanding == 0){
    80003a82:	04091463          	bnez	s2,80003aca <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80003a86:	0001c497          	auipc	s1,0x1c
    80003a8a:	fba48493          	add	s1,s1,-70 # 8001fa40 <log>
    80003a8e:	4785                	li	a5,1
    80003a90:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003a92:	8526                	mv	a0,s1
    80003a94:	9a4fd0ef          	jal	80000c38 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003a98:	54dc                	lw	a5,44(s1)
    80003a9a:	04f04b63          	bgtz	a5,80003af0 <end_op+0x9c>
    acquire(&log.lock);
    80003a9e:	0001c497          	auipc	s1,0x1c
    80003aa2:	fa248493          	add	s1,s1,-94 # 8001fa40 <log>
    80003aa6:	8526                	mv	a0,s1
    80003aa8:	8f8fd0ef          	jal	80000ba0 <acquire>
    log.committing = 0;
    80003aac:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    80003ab0:	8526                	mv	a0,s1
    80003ab2:	b96fe0ef          	jal	80001e48 <wakeup>
    release(&log.lock);
    80003ab6:	8526                	mv	a0,s1
    80003ab8:	980fd0ef          	jal	80000c38 <release>
}
    80003abc:	a00d                	j	80003ade <end_op+0x8a>
    panic("log.committing");
    80003abe:	00004517          	auipc	a0,0x4
    80003ac2:	bea50513          	add	a0,a0,-1046 # 800076a8 <syscalls+0x218>
    80003ac6:	c99fc0ef          	jal	8000075e <panic>
    wakeup(&log);
    80003aca:	0001c497          	auipc	s1,0x1c
    80003ace:	f7648493          	add	s1,s1,-138 # 8001fa40 <log>
    80003ad2:	8526                	mv	a0,s1
    80003ad4:	b74fe0ef          	jal	80001e48 <wakeup>
  release(&log.lock);
    80003ad8:	8526                	mv	a0,s1
    80003ada:	95efd0ef          	jal	80000c38 <release>
}
    80003ade:	70e2                	ld	ra,56(sp)
    80003ae0:	7442                	ld	s0,48(sp)
    80003ae2:	74a2                	ld	s1,40(sp)
    80003ae4:	7902                	ld	s2,32(sp)
    80003ae6:	69e2                	ld	s3,24(sp)
    80003ae8:	6a42                	ld	s4,16(sp)
    80003aea:	6aa2                	ld	s5,8(sp)
    80003aec:	6121                	add	sp,sp,64
    80003aee:	8082                	ret
  for (tail = 0; tail < log.lh.n; tail++) {
    80003af0:	0001ca97          	auipc	s5,0x1c
    80003af4:	f80a8a93          	add	s5,s5,-128 # 8001fa70 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003af8:	0001ca17          	auipc	s4,0x1c
    80003afc:	f48a0a13          	add	s4,s4,-184 # 8001fa40 <log>
    80003b00:	018a2583          	lw	a1,24(s4)
    80003b04:	012585bb          	addw	a1,a1,s2
    80003b08:	2585                	addw	a1,a1,1
    80003b0a:	028a2503          	lw	a0,40(s4)
    80003b0e:	f5bfe0ef          	jal	80002a68 <bread>
    80003b12:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003b14:	000aa583          	lw	a1,0(s5)
    80003b18:	028a2503          	lw	a0,40(s4)
    80003b1c:	f4dfe0ef          	jal	80002a68 <bread>
    80003b20:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003b22:	40000613          	li	a2,1024
    80003b26:	05850593          	add	a1,a0,88
    80003b2a:	05848513          	add	a0,s1,88
    80003b2e:	9a2fd0ef          	jal	80000cd0 <memmove>
    bwrite(to);  // write the log
    80003b32:	8526                	mv	a0,s1
    80003b34:	80aff0ef          	jal	80002b3e <bwrite>
    brelse(from);
    80003b38:	854e                	mv	a0,s3
    80003b3a:	836ff0ef          	jal	80002b70 <brelse>
    brelse(to);
    80003b3e:	8526                	mv	a0,s1
    80003b40:	830ff0ef          	jal	80002b70 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003b44:	2905                	addw	s2,s2,1
    80003b46:	0a91                	add	s5,s5,4
    80003b48:	02ca2783          	lw	a5,44(s4)
    80003b4c:	faf94ae3          	blt	s2,a5,80003b00 <end_op+0xac>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80003b50:	d11ff0ef          	jal	80003860 <write_head>
    install_trans(0); // Now install writes to home locations
    80003b54:	4501                	li	a0,0
    80003b56:	d69ff0ef          	jal	800038be <install_trans>
    log.lh.n = 0;
    80003b5a:	0001c797          	auipc	a5,0x1c
    80003b5e:	f007a923          	sw	zero,-238(a5) # 8001fa6c <log+0x2c>
    write_head();    // Erase the transaction from the log
    80003b62:	cffff0ef          	jal	80003860 <write_head>
    80003b66:	bf25                	j	80003a9e <end_op+0x4a>

0000000080003b68 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003b68:	1101                	add	sp,sp,-32
    80003b6a:	ec06                	sd	ra,24(sp)
    80003b6c:	e822                	sd	s0,16(sp)
    80003b6e:	e426                	sd	s1,8(sp)
    80003b70:	e04a                	sd	s2,0(sp)
    80003b72:	1000                	add	s0,sp,32
    80003b74:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003b76:	0001c917          	auipc	s2,0x1c
    80003b7a:	eca90913          	add	s2,s2,-310 # 8001fa40 <log>
    80003b7e:	854a                	mv	a0,s2
    80003b80:	820fd0ef          	jal	80000ba0 <acquire>
  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    80003b84:	02c92603          	lw	a2,44(s2)
    80003b88:	47f5                	li	a5,29
    80003b8a:	06c7c363          	blt	a5,a2,80003bf0 <log_write+0x88>
    80003b8e:	0001c797          	auipc	a5,0x1c
    80003b92:	ece7a783          	lw	a5,-306(a5) # 8001fa5c <log+0x1c>
    80003b96:	37fd                	addw	a5,a5,-1
    80003b98:	04f65c63          	bge	a2,a5,80003bf0 <log_write+0x88>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003b9c:	0001c797          	auipc	a5,0x1c
    80003ba0:	ec47a783          	lw	a5,-316(a5) # 8001fa60 <log+0x20>
    80003ba4:	04f05c63          	blez	a5,80003bfc <log_write+0x94>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003ba8:	4781                	li	a5,0
    80003baa:	04c05f63          	blez	a2,80003c08 <log_write+0xa0>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003bae:	44cc                	lw	a1,12(s1)
    80003bb0:	0001c717          	auipc	a4,0x1c
    80003bb4:	ec070713          	add	a4,a4,-320 # 8001fa70 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80003bb8:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003bba:	4314                	lw	a3,0(a4)
    80003bbc:	04b68663          	beq	a3,a1,80003c08 <log_write+0xa0>
  for (i = 0; i < log.lh.n; i++) {
    80003bc0:	2785                	addw	a5,a5,1
    80003bc2:	0711                	add	a4,a4,4
    80003bc4:	fef61be3          	bne	a2,a5,80003bba <log_write+0x52>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003bc8:	0621                	add	a2,a2,8
    80003bca:	060a                	sll	a2,a2,0x2
    80003bcc:	0001c797          	auipc	a5,0x1c
    80003bd0:	e7478793          	add	a5,a5,-396 # 8001fa40 <log>
    80003bd4:	97b2                	add	a5,a5,a2
    80003bd6:	44d8                	lw	a4,12(s1)
    80003bd8:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80003bda:	8526                	mv	a0,s1
    80003bdc:	81cff0ef          	jal	80002bf8 <bpin>
    log.lh.n++;
    80003be0:	0001c717          	auipc	a4,0x1c
    80003be4:	e6070713          	add	a4,a4,-416 # 8001fa40 <log>
    80003be8:	575c                	lw	a5,44(a4)
    80003bea:	2785                	addw	a5,a5,1
    80003bec:	d75c                	sw	a5,44(a4)
    80003bee:	a80d                	j	80003c20 <log_write+0xb8>
    panic("too big a transaction");
    80003bf0:	00004517          	auipc	a0,0x4
    80003bf4:	ac850513          	add	a0,a0,-1336 # 800076b8 <syscalls+0x228>
    80003bf8:	b67fc0ef          	jal	8000075e <panic>
    panic("log_write outside of trans");
    80003bfc:	00004517          	auipc	a0,0x4
    80003c00:	ad450513          	add	a0,a0,-1324 # 800076d0 <syscalls+0x240>
    80003c04:	b5bfc0ef          	jal	8000075e <panic>
  log.lh.block[i] = b->blockno;
    80003c08:	00878693          	add	a3,a5,8
    80003c0c:	068a                	sll	a3,a3,0x2
    80003c0e:	0001c717          	auipc	a4,0x1c
    80003c12:	e3270713          	add	a4,a4,-462 # 8001fa40 <log>
    80003c16:	9736                	add	a4,a4,a3
    80003c18:	44d4                	lw	a3,12(s1)
    80003c1a:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80003c1c:	faf60fe3          	beq	a2,a5,80003bda <log_write+0x72>
  }
  release(&log.lock);
    80003c20:	0001c517          	auipc	a0,0x1c
    80003c24:	e2050513          	add	a0,a0,-480 # 8001fa40 <log>
    80003c28:	810fd0ef          	jal	80000c38 <release>
}
    80003c2c:	60e2                	ld	ra,24(sp)
    80003c2e:	6442                	ld	s0,16(sp)
    80003c30:	64a2                	ld	s1,8(sp)
    80003c32:	6902                	ld	s2,0(sp)
    80003c34:	6105                	add	sp,sp,32
    80003c36:	8082                	ret

0000000080003c38 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80003c38:	1101                	add	sp,sp,-32
    80003c3a:	ec06                	sd	ra,24(sp)
    80003c3c:	e822                	sd	s0,16(sp)
    80003c3e:	e426                	sd	s1,8(sp)
    80003c40:	e04a                	sd	s2,0(sp)
    80003c42:	1000                	add	s0,sp,32
    80003c44:	84aa                	mv	s1,a0
    80003c46:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80003c48:	00004597          	auipc	a1,0x4
    80003c4c:	aa858593          	add	a1,a1,-1368 # 800076f0 <syscalls+0x260>
    80003c50:	0521                	add	a0,a0,8
    80003c52:	ecffc0ef          	jal	80000b20 <initlock>
  lk->name = name;
    80003c56:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80003c5a:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003c5e:	0204a423          	sw	zero,40(s1)
}
    80003c62:	60e2                	ld	ra,24(sp)
    80003c64:	6442                	ld	s0,16(sp)
    80003c66:	64a2                	ld	s1,8(sp)
    80003c68:	6902                	ld	s2,0(sp)
    80003c6a:	6105                	add	sp,sp,32
    80003c6c:	8082                	ret

0000000080003c6e <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80003c6e:	1101                	add	sp,sp,-32
    80003c70:	ec06                	sd	ra,24(sp)
    80003c72:	e822                	sd	s0,16(sp)
    80003c74:	e426                	sd	s1,8(sp)
    80003c76:	e04a                	sd	s2,0(sp)
    80003c78:	1000                	add	s0,sp,32
    80003c7a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003c7c:	00850913          	add	s2,a0,8
    80003c80:	854a                	mv	a0,s2
    80003c82:	f1ffc0ef          	jal	80000ba0 <acquire>
  while (lk->locked) {
    80003c86:	409c                	lw	a5,0(s1)
    80003c88:	c799                	beqz	a5,80003c96 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80003c8a:	85ca                	mv	a1,s2
    80003c8c:	8526                	mv	a0,s1
    80003c8e:	96efe0ef          	jal	80001dfc <sleep>
  while (lk->locked) {
    80003c92:	409c                	lw	a5,0(s1)
    80003c94:	fbfd                	bnez	a5,80003c8a <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80003c96:	4785                	li	a5,1
    80003c98:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80003c9a:	b97fd0ef          	jal	80001830 <myproc>
    80003c9e:	591c                	lw	a5,48(a0)
    80003ca0:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80003ca2:	854a                	mv	a0,s2
    80003ca4:	f95fc0ef          	jal	80000c38 <release>
}
    80003ca8:	60e2                	ld	ra,24(sp)
    80003caa:	6442                	ld	s0,16(sp)
    80003cac:	64a2                	ld	s1,8(sp)
    80003cae:	6902                	ld	s2,0(sp)
    80003cb0:	6105                	add	sp,sp,32
    80003cb2:	8082                	ret

0000000080003cb4 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80003cb4:	1101                	add	sp,sp,-32
    80003cb6:	ec06                	sd	ra,24(sp)
    80003cb8:	e822                	sd	s0,16(sp)
    80003cba:	e426                	sd	s1,8(sp)
    80003cbc:	e04a                	sd	s2,0(sp)
    80003cbe:	1000                	add	s0,sp,32
    80003cc0:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003cc2:	00850913          	add	s2,a0,8
    80003cc6:	854a                	mv	a0,s2
    80003cc8:	ed9fc0ef          	jal	80000ba0 <acquire>
  lk->locked = 0;
    80003ccc:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003cd0:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80003cd4:	8526                	mv	a0,s1
    80003cd6:	972fe0ef          	jal	80001e48 <wakeup>
  release(&lk->lk);
    80003cda:	854a                	mv	a0,s2
    80003cdc:	f5dfc0ef          	jal	80000c38 <release>
}
    80003ce0:	60e2                	ld	ra,24(sp)
    80003ce2:	6442                	ld	s0,16(sp)
    80003ce4:	64a2                	ld	s1,8(sp)
    80003ce6:	6902                	ld	s2,0(sp)
    80003ce8:	6105                	add	sp,sp,32
    80003cea:	8082                	ret

0000000080003cec <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80003cec:	7179                	add	sp,sp,-48
    80003cee:	f406                	sd	ra,40(sp)
    80003cf0:	f022                	sd	s0,32(sp)
    80003cf2:	ec26                	sd	s1,24(sp)
    80003cf4:	e84a                	sd	s2,16(sp)
    80003cf6:	e44e                	sd	s3,8(sp)
    80003cf8:	1800                	add	s0,sp,48
    80003cfa:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80003cfc:	00850913          	add	s2,a0,8
    80003d00:	854a                	mv	a0,s2
    80003d02:	e9ffc0ef          	jal	80000ba0 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80003d06:	409c                	lw	a5,0(s1)
    80003d08:	ef89                	bnez	a5,80003d22 <holdingsleep+0x36>
    80003d0a:	4481                	li	s1,0
  release(&lk->lk);
    80003d0c:	854a                	mv	a0,s2
    80003d0e:	f2bfc0ef          	jal	80000c38 <release>
  return r;
}
    80003d12:	8526                	mv	a0,s1
    80003d14:	70a2                	ld	ra,40(sp)
    80003d16:	7402                	ld	s0,32(sp)
    80003d18:	64e2                	ld	s1,24(sp)
    80003d1a:	6942                	ld	s2,16(sp)
    80003d1c:	69a2                	ld	s3,8(sp)
    80003d1e:	6145                	add	sp,sp,48
    80003d20:	8082                	ret
  r = lk->locked && (lk->pid == myproc()->pid);
    80003d22:	0284a983          	lw	s3,40(s1)
    80003d26:	b0bfd0ef          	jal	80001830 <myproc>
    80003d2a:	5904                	lw	s1,48(a0)
    80003d2c:	413484b3          	sub	s1,s1,s3
    80003d30:	0014b493          	seqz	s1,s1
    80003d34:	bfe1                	j	80003d0c <holdingsleep+0x20>

0000000080003d36 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80003d36:	1141                	add	sp,sp,-16
    80003d38:	e406                	sd	ra,8(sp)
    80003d3a:	e022                	sd	s0,0(sp)
    80003d3c:	0800                	add	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80003d3e:	00004597          	auipc	a1,0x4
    80003d42:	9c258593          	add	a1,a1,-1598 # 80007700 <syscalls+0x270>
    80003d46:	0001c517          	auipc	a0,0x1c
    80003d4a:	e4250513          	add	a0,a0,-446 # 8001fb88 <ftable>
    80003d4e:	dd3fc0ef          	jal	80000b20 <initlock>
}
    80003d52:	60a2                	ld	ra,8(sp)
    80003d54:	6402                	ld	s0,0(sp)
    80003d56:	0141                	add	sp,sp,16
    80003d58:	8082                	ret

0000000080003d5a <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80003d5a:	1101                	add	sp,sp,-32
    80003d5c:	ec06                	sd	ra,24(sp)
    80003d5e:	e822                	sd	s0,16(sp)
    80003d60:	e426                	sd	s1,8(sp)
    80003d62:	1000                	add	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80003d64:	0001c517          	auipc	a0,0x1c
    80003d68:	e2450513          	add	a0,a0,-476 # 8001fb88 <ftable>
    80003d6c:	e35fc0ef          	jal	80000ba0 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80003d70:	0001c497          	auipc	s1,0x1c
    80003d74:	e3048493          	add	s1,s1,-464 # 8001fba0 <ftable+0x18>
    80003d78:	0001d717          	auipc	a4,0x1d
    80003d7c:	dc870713          	add	a4,a4,-568 # 80020b40 <disk>
    if(f->ref == 0){
    80003d80:	40dc                	lw	a5,4(s1)
    80003d82:	cf89                	beqz	a5,80003d9c <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80003d84:	02848493          	add	s1,s1,40
    80003d88:	fee49ce3          	bne	s1,a4,80003d80 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80003d8c:	0001c517          	auipc	a0,0x1c
    80003d90:	dfc50513          	add	a0,a0,-516 # 8001fb88 <ftable>
    80003d94:	ea5fc0ef          	jal	80000c38 <release>
  return 0;
    80003d98:	4481                	li	s1,0
    80003d9a:	a809                	j	80003dac <filealloc+0x52>
      f->ref = 1;
    80003d9c:	4785                	li	a5,1
    80003d9e:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80003da0:	0001c517          	auipc	a0,0x1c
    80003da4:	de850513          	add	a0,a0,-536 # 8001fb88 <ftable>
    80003da8:	e91fc0ef          	jal	80000c38 <release>
}
    80003dac:	8526                	mv	a0,s1
    80003dae:	60e2                	ld	ra,24(sp)
    80003db0:	6442                	ld	s0,16(sp)
    80003db2:	64a2                	ld	s1,8(sp)
    80003db4:	6105                	add	sp,sp,32
    80003db6:	8082                	ret

0000000080003db8 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80003db8:	1101                	add	sp,sp,-32
    80003dba:	ec06                	sd	ra,24(sp)
    80003dbc:	e822                	sd	s0,16(sp)
    80003dbe:	e426                	sd	s1,8(sp)
    80003dc0:	1000                	add	s0,sp,32
    80003dc2:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80003dc4:	0001c517          	auipc	a0,0x1c
    80003dc8:	dc450513          	add	a0,a0,-572 # 8001fb88 <ftable>
    80003dcc:	dd5fc0ef          	jal	80000ba0 <acquire>
  if(f->ref < 1)
    80003dd0:	40dc                	lw	a5,4(s1)
    80003dd2:	02f05063          	blez	a5,80003df2 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80003dd6:	2785                	addw	a5,a5,1
    80003dd8:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80003dda:	0001c517          	auipc	a0,0x1c
    80003dde:	dae50513          	add	a0,a0,-594 # 8001fb88 <ftable>
    80003de2:	e57fc0ef          	jal	80000c38 <release>
  return f;
}
    80003de6:	8526                	mv	a0,s1
    80003de8:	60e2                	ld	ra,24(sp)
    80003dea:	6442                	ld	s0,16(sp)
    80003dec:	64a2                	ld	s1,8(sp)
    80003dee:	6105                	add	sp,sp,32
    80003df0:	8082                	ret
    panic("filedup");
    80003df2:	00004517          	auipc	a0,0x4
    80003df6:	91650513          	add	a0,a0,-1770 # 80007708 <syscalls+0x278>
    80003dfa:	965fc0ef          	jal	8000075e <panic>

0000000080003dfe <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80003dfe:	7139                	add	sp,sp,-64
    80003e00:	fc06                	sd	ra,56(sp)
    80003e02:	f822                	sd	s0,48(sp)
    80003e04:	f426                	sd	s1,40(sp)
    80003e06:	f04a                	sd	s2,32(sp)
    80003e08:	ec4e                	sd	s3,24(sp)
    80003e0a:	e852                	sd	s4,16(sp)
    80003e0c:	e456                	sd	s5,8(sp)
    80003e0e:	0080                	add	s0,sp,64
    80003e10:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80003e12:	0001c517          	auipc	a0,0x1c
    80003e16:	d7650513          	add	a0,a0,-650 # 8001fb88 <ftable>
    80003e1a:	d87fc0ef          	jal	80000ba0 <acquire>
  if(f->ref < 1)
    80003e1e:	40dc                	lw	a5,4(s1)
    80003e20:	04f05963          	blez	a5,80003e72 <fileclose+0x74>
    panic("fileclose");
  if(--f->ref > 0){
    80003e24:	37fd                	addw	a5,a5,-1
    80003e26:	0007871b          	sext.w	a4,a5
    80003e2a:	c0dc                	sw	a5,4(s1)
    80003e2c:	04e04963          	bgtz	a4,80003e7e <fileclose+0x80>
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80003e30:	0004a903          	lw	s2,0(s1)
    80003e34:	0094ca83          	lbu	s5,9(s1)
    80003e38:	0104ba03          	ld	s4,16(s1)
    80003e3c:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80003e40:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80003e44:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80003e48:	0001c517          	auipc	a0,0x1c
    80003e4c:	d4050513          	add	a0,a0,-704 # 8001fb88 <ftable>
    80003e50:	de9fc0ef          	jal	80000c38 <release>

  if(ff.type == FD_PIPE){
    80003e54:	4785                	li	a5,1
    80003e56:	04f90363          	beq	s2,a5,80003e9c <fileclose+0x9e>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80003e5a:	3979                	addw	s2,s2,-2
    80003e5c:	4785                	li	a5,1
    80003e5e:	0327e663          	bltu	a5,s2,80003e8a <fileclose+0x8c>
    begin_op();
    80003e62:	b89ff0ef          	jal	800039ea <begin_op>
    iput(ff.ip);
    80003e66:	854e                	mv	a0,s3
    80003e68:	c92ff0ef          	jal	800032fa <iput>
    end_op();
    80003e6c:	be9ff0ef          	jal	80003a54 <end_op>
    80003e70:	a829                	j	80003e8a <fileclose+0x8c>
    panic("fileclose");
    80003e72:	00004517          	auipc	a0,0x4
    80003e76:	89e50513          	add	a0,a0,-1890 # 80007710 <syscalls+0x280>
    80003e7a:	8e5fc0ef          	jal	8000075e <panic>
    release(&ftable.lock);
    80003e7e:	0001c517          	auipc	a0,0x1c
    80003e82:	d0a50513          	add	a0,a0,-758 # 8001fb88 <ftable>
    80003e86:	db3fc0ef          	jal	80000c38 <release>
  }
}
    80003e8a:	70e2                	ld	ra,56(sp)
    80003e8c:	7442                	ld	s0,48(sp)
    80003e8e:	74a2                	ld	s1,40(sp)
    80003e90:	7902                	ld	s2,32(sp)
    80003e92:	69e2                	ld	s3,24(sp)
    80003e94:	6a42                	ld	s4,16(sp)
    80003e96:	6aa2                	ld	s5,8(sp)
    80003e98:	6121                	add	sp,sp,64
    80003e9a:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80003e9c:	85d6                	mv	a1,s5
    80003e9e:	8552                	mv	a0,s4
    80003ea0:	2e8000ef          	jal	80004188 <pipeclose>
    80003ea4:	b7dd                	j	80003e8a <fileclose+0x8c>

0000000080003ea6 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80003ea6:	715d                	add	sp,sp,-80
    80003ea8:	e486                	sd	ra,72(sp)
    80003eaa:	e0a2                	sd	s0,64(sp)
    80003eac:	fc26                	sd	s1,56(sp)
    80003eae:	f84a                	sd	s2,48(sp)
    80003eb0:	f44e                	sd	s3,40(sp)
    80003eb2:	0880                	add	s0,sp,80
    80003eb4:	84aa                	mv	s1,a0
    80003eb6:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80003eb8:	979fd0ef          	jal	80001830 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80003ebc:	409c                	lw	a5,0(s1)
    80003ebe:	37f9                	addw	a5,a5,-2
    80003ec0:	4705                	li	a4,1
    80003ec2:	02f76f63          	bltu	a4,a5,80003f00 <filestat+0x5a>
    80003ec6:	892a                	mv	s2,a0
    ilock(f->ip);
    80003ec8:	6c88                	ld	a0,24(s1)
    80003eca:	ab2ff0ef          	jal	8000317c <ilock>
    stati(f->ip, &st);
    80003ece:	fb840593          	add	a1,s0,-72
    80003ed2:	6c88                	ld	a0,24(s1)
    80003ed4:	cceff0ef          	jal	800033a2 <stati>
    iunlock(f->ip);
    80003ed8:	6c88                	ld	a0,24(s1)
    80003eda:	b4cff0ef          	jal	80003226 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80003ede:	46e1                	li	a3,24
    80003ee0:	fb840613          	add	a2,s0,-72
    80003ee4:	85ce                	mv	a1,s3
    80003ee6:	05093503          	ld	a0,80(s2)
    80003eea:	dfefd0ef          	jal	800014e8 <copyout>
    80003eee:	41f5551b          	sraw	a0,a0,0x1f
      return -1;
    return 0;
  }
  return -1;
}
    80003ef2:	60a6                	ld	ra,72(sp)
    80003ef4:	6406                	ld	s0,64(sp)
    80003ef6:	74e2                	ld	s1,56(sp)
    80003ef8:	7942                	ld	s2,48(sp)
    80003efa:	79a2                	ld	s3,40(sp)
    80003efc:	6161                	add	sp,sp,80
    80003efe:	8082                	ret
  return -1;
    80003f00:	557d                	li	a0,-1
    80003f02:	bfc5                	j	80003ef2 <filestat+0x4c>

0000000080003f04 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80003f04:	7179                	add	sp,sp,-48
    80003f06:	f406                	sd	ra,40(sp)
    80003f08:	f022                	sd	s0,32(sp)
    80003f0a:	ec26                	sd	s1,24(sp)
    80003f0c:	e84a                	sd	s2,16(sp)
    80003f0e:	e44e                	sd	s3,8(sp)
    80003f10:	1800                	add	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80003f12:	00854783          	lbu	a5,8(a0)
    80003f16:	cbc1                	beqz	a5,80003fa6 <fileread+0xa2>
    80003f18:	84aa                	mv	s1,a0
    80003f1a:	89ae                	mv	s3,a1
    80003f1c:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80003f1e:	411c                	lw	a5,0(a0)
    80003f20:	4705                	li	a4,1
    80003f22:	04e78363          	beq	a5,a4,80003f68 <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80003f26:	470d                	li	a4,3
    80003f28:	04e78563          	beq	a5,a4,80003f72 <fileread+0x6e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80003f2c:	4709                	li	a4,2
    80003f2e:	06e79663          	bne	a5,a4,80003f9a <fileread+0x96>
    ilock(f->ip);
    80003f32:	6d08                	ld	a0,24(a0)
    80003f34:	a48ff0ef          	jal	8000317c <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80003f38:	874a                	mv	a4,s2
    80003f3a:	5094                	lw	a3,32(s1)
    80003f3c:	864e                	mv	a2,s3
    80003f3e:	4585                	li	a1,1
    80003f40:	6c88                	ld	a0,24(s1)
    80003f42:	c8aff0ef          	jal	800033cc <readi>
    80003f46:	892a                	mv	s2,a0
    80003f48:	00a05563          	blez	a0,80003f52 <fileread+0x4e>
      f->off += r;
    80003f4c:	509c                	lw	a5,32(s1)
    80003f4e:	9fa9                	addw	a5,a5,a0
    80003f50:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80003f52:	6c88                	ld	a0,24(s1)
    80003f54:	ad2ff0ef          	jal	80003226 <iunlock>
  } else {
    panic("fileread");
  }

  return r;
}
    80003f58:	854a                	mv	a0,s2
    80003f5a:	70a2                	ld	ra,40(sp)
    80003f5c:	7402                	ld	s0,32(sp)
    80003f5e:	64e2                	ld	s1,24(sp)
    80003f60:	6942                	ld	s2,16(sp)
    80003f62:	69a2                	ld	s3,8(sp)
    80003f64:	6145                	add	sp,sp,48
    80003f66:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80003f68:	6908                	ld	a0,16(a0)
    80003f6a:	34a000ef          	jal	800042b4 <piperead>
    80003f6e:	892a                	mv	s2,a0
    80003f70:	b7e5                	j	80003f58 <fileread+0x54>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80003f72:	02451783          	lh	a5,36(a0)
    80003f76:	03079693          	sll	a3,a5,0x30
    80003f7a:	92c1                	srl	a3,a3,0x30
    80003f7c:	4725                	li	a4,9
    80003f7e:	02d76663          	bltu	a4,a3,80003faa <fileread+0xa6>
    80003f82:	0792                	sll	a5,a5,0x4
    80003f84:	0001c717          	auipc	a4,0x1c
    80003f88:	b6470713          	add	a4,a4,-1180 # 8001fae8 <devsw>
    80003f8c:	97ba                	add	a5,a5,a4
    80003f8e:	639c                	ld	a5,0(a5)
    80003f90:	cf99                	beqz	a5,80003fae <fileread+0xaa>
    r = devsw[f->major].read(1, addr, n);
    80003f92:	4505                	li	a0,1
    80003f94:	9782                	jalr	a5
    80003f96:	892a                	mv	s2,a0
    80003f98:	b7c1                	j	80003f58 <fileread+0x54>
    panic("fileread");
    80003f9a:	00003517          	auipc	a0,0x3
    80003f9e:	78650513          	add	a0,a0,1926 # 80007720 <syscalls+0x290>
    80003fa2:	fbcfc0ef          	jal	8000075e <panic>
    return -1;
    80003fa6:	597d                	li	s2,-1
    80003fa8:	bf45                	j	80003f58 <fileread+0x54>
      return -1;
    80003faa:	597d                	li	s2,-1
    80003fac:	b775                	j	80003f58 <fileread+0x54>
    80003fae:	597d                	li	s2,-1
    80003fb0:	b765                	j	80003f58 <fileread+0x54>

0000000080003fb2 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80003fb2:	00954783          	lbu	a5,9(a0)
    80003fb6:	10078063          	beqz	a5,800040b6 <filewrite+0x104>
{
    80003fba:	715d                	add	sp,sp,-80
    80003fbc:	e486                	sd	ra,72(sp)
    80003fbe:	e0a2                	sd	s0,64(sp)
    80003fc0:	fc26                	sd	s1,56(sp)
    80003fc2:	f84a                	sd	s2,48(sp)
    80003fc4:	f44e                	sd	s3,40(sp)
    80003fc6:	f052                	sd	s4,32(sp)
    80003fc8:	ec56                	sd	s5,24(sp)
    80003fca:	e85a                	sd	s6,16(sp)
    80003fcc:	e45e                	sd	s7,8(sp)
    80003fce:	e062                	sd	s8,0(sp)
    80003fd0:	0880                	add	s0,sp,80
    80003fd2:	892a                	mv	s2,a0
    80003fd4:	8b2e                	mv	s6,a1
    80003fd6:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    80003fd8:	411c                	lw	a5,0(a0)
    80003fda:	4705                	li	a4,1
    80003fdc:	02e78263          	beq	a5,a4,80004000 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80003fe0:	470d                	li	a4,3
    80003fe2:	02e78363          	beq	a5,a4,80004008 <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80003fe6:	4709                	li	a4,2
    80003fe8:	0ce79163          	bne	a5,a4,800040aa <filewrite+0xf8>
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80003fec:	08c05f63          	blez	a2,8000408a <filewrite+0xd8>
    int i = 0;
    80003ff0:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    80003ff2:	6b85                	lui	s7,0x1
    80003ff4:	c00b8b93          	add	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80003ff8:	6c05                	lui	s8,0x1
    80003ffa:	c00c0c1b          	addw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    80003ffe:	a8b5                	j	8000407a <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    80004000:	6908                	ld	a0,16(a0)
    80004002:	1de000ef          	jal	800041e0 <pipewrite>
    80004006:	a071                	j	80004092 <filewrite+0xe0>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004008:	02451783          	lh	a5,36(a0)
    8000400c:	03079693          	sll	a3,a5,0x30
    80004010:	92c1                	srl	a3,a3,0x30
    80004012:	4725                	li	a4,9
    80004014:	0ad76363          	bltu	a4,a3,800040ba <filewrite+0x108>
    80004018:	0792                	sll	a5,a5,0x4
    8000401a:	0001c717          	auipc	a4,0x1c
    8000401e:	ace70713          	add	a4,a4,-1330 # 8001fae8 <devsw>
    80004022:	97ba                	add	a5,a5,a4
    80004024:	679c                	ld	a5,8(a5)
    80004026:	cfc1                	beqz	a5,800040be <filewrite+0x10c>
    ret = devsw[f->major].write(1, addr, n);
    80004028:	4505                	li	a0,1
    8000402a:	9782                	jalr	a5
    8000402c:	a09d                	j	80004092 <filewrite+0xe0>
      if(n1 > max)
    8000402e:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    80004032:	9b9ff0ef          	jal	800039ea <begin_op>
      ilock(f->ip);
    80004036:	01893503          	ld	a0,24(s2)
    8000403a:	942ff0ef          	jal	8000317c <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000403e:	8756                	mv	a4,s5
    80004040:	02092683          	lw	a3,32(s2)
    80004044:	01698633          	add	a2,s3,s6
    80004048:	4585                	li	a1,1
    8000404a:	01893503          	ld	a0,24(s2)
    8000404e:	c62ff0ef          	jal	800034b0 <writei>
    80004052:	84aa                	mv	s1,a0
    80004054:	00a05763          	blez	a0,80004062 <filewrite+0xb0>
        f->off += r;
    80004058:	02092783          	lw	a5,32(s2)
    8000405c:	9fa9                	addw	a5,a5,a0
    8000405e:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004062:	01893503          	ld	a0,24(s2)
    80004066:	9c0ff0ef          	jal	80003226 <iunlock>
      end_op();
    8000406a:	9ebff0ef          	jal	80003a54 <end_op>

      if(r != n1){
    8000406e:	009a9f63          	bne	s5,s1,8000408c <filewrite+0xda>
        // error from writei
        break;
      }
      i += r;
    80004072:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004076:	0149db63          	bge	s3,s4,8000408c <filewrite+0xda>
      int n1 = n - i;
    8000407a:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    8000407e:	0004879b          	sext.w	a5,s1
    80004082:	fafbd6e3          	bge	s7,a5,8000402e <filewrite+0x7c>
    80004086:	84e2                	mv	s1,s8
    80004088:	b75d                	j	8000402e <filewrite+0x7c>
    int i = 0;
    8000408a:	4981                	li	s3,0
    }
    ret = (i == n ? n : -1);
    8000408c:	033a1b63          	bne	s4,s3,800040c2 <filewrite+0x110>
    80004090:	8552                	mv	a0,s4
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004092:	60a6                	ld	ra,72(sp)
    80004094:	6406                	ld	s0,64(sp)
    80004096:	74e2                	ld	s1,56(sp)
    80004098:	7942                	ld	s2,48(sp)
    8000409a:	79a2                	ld	s3,40(sp)
    8000409c:	7a02                	ld	s4,32(sp)
    8000409e:	6ae2                	ld	s5,24(sp)
    800040a0:	6b42                	ld	s6,16(sp)
    800040a2:	6ba2                	ld	s7,8(sp)
    800040a4:	6c02                	ld	s8,0(sp)
    800040a6:	6161                	add	sp,sp,80
    800040a8:	8082                	ret
    panic("filewrite");
    800040aa:	00003517          	auipc	a0,0x3
    800040ae:	68650513          	add	a0,a0,1670 # 80007730 <syscalls+0x2a0>
    800040b2:	eacfc0ef          	jal	8000075e <panic>
    return -1;
    800040b6:	557d                	li	a0,-1
}
    800040b8:	8082                	ret
      return -1;
    800040ba:	557d                	li	a0,-1
    800040bc:	bfd9                	j	80004092 <filewrite+0xe0>
    800040be:	557d                	li	a0,-1
    800040c0:	bfc9                	j	80004092 <filewrite+0xe0>
    ret = (i == n ? n : -1);
    800040c2:	557d                	li	a0,-1
    800040c4:	b7f9                	j	80004092 <filewrite+0xe0>

00000000800040c6 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800040c6:	7179                	add	sp,sp,-48
    800040c8:	f406                	sd	ra,40(sp)
    800040ca:	f022                	sd	s0,32(sp)
    800040cc:	ec26                	sd	s1,24(sp)
    800040ce:	e84a                	sd	s2,16(sp)
    800040d0:	e44e                	sd	s3,8(sp)
    800040d2:	e052                	sd	s4,0(sp)
    800040d4:	1800                	add	s0,sp,48
    800040d6:	84aa                	mv	s1,a0
    800040d8:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800040da:	0005b023          	sd	zero,0(a1)
    800040de:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800040e2:	c79ff0ef          	jal	80003d5a <filealloc>
    800040e6:	e088                	sd	a0,0(s1)
    800040e8:	cd35                	beqz	a0,80004164 <pipealloc+0x9e>
    800040ea:	c71ff0ef          	jal	80003d5a <filealloc>
    800040ee:	00aa3023          	sd	a0,0(s4)
    800040f2:	c52d                	beqz	a0,8000415c <pipealloc+0x96>
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    800040f4:	9ddfc0ef          	jal	80000ad0 <kalloc>
    800040f8:	892a                	mv	s2,a0
    800040fa:	cd31                	beqz	a0,80004156 <pipealloc+0x90>
    goto bad;
  pi->readopen = 1;
    800040fc:	4985                	li	s3,1
    800040fe:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004102:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004106:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    8000410a:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    8000410e:	00003597          	auipc	a1,0x3
    80004112:	63258593          	add	a1,a1,1586 # 80007740 <syscalls+0x2b0>
    80004116:	a0bfc0ef          	jal	80000b20 <initlock>
  (*f0)->type = FD_PIPE;
    8000411a:	609c                	ld	a5,0(s1)
    8000411c:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004120:	609c                	ld	a5,0(s1)
    80004122:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004126:	609c                	ld	a5,0(s1)
    80004128:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    8000412c:	609c                	ld	a5,0(s1)
    8000412e:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004132:	000a3783          	ld	a5,0(s4)
    80004136:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    8000413a:	000a3783          	ld	a5,0(s4)
    8000413e:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004142:	000a3783          	ld	a5,0(s4)
    80004146:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    8000414a:	000a3783          	ld	a5,0(s4)
    8000414e:	0127b823          	sd	s2,16(a5)
  return 0;
    80004152:	4501                	li	a0,0
    80004154:	a005                	j	80004174 <pipealloc+0xae>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80004156:	6088                	ld	a0,0(s1)
    80004158:	e501                	bnez	a0,80004160 <pipealloc+0x9a>
    8000415a:	a029                	j	80004164 <pipealloc+0x9e>
    8000415c:	6088                	ld	a0,0(s1)
    8000415e:	c11d                	beqz	a0,80004184 <pipealloc+0xbe>
    fileclose(*f0);
    80004160:	c9fff0ef          	jal	80003dfe <fileclose>
  if(*f1)
    80004164:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004168:	557d                	li	a0,-1
  if(*f1)
    8000416a:	c789                	beqz	a5,80004174 <pipealloc+0xae>
    fileclose(*f1);
    8000416c:	853e                	mv	a0,a5
    8000416e:	c91ff0ef          	jal	80003dfe <fileclose>
  return -1;
    80004172:	557d                	li	a0,-1
}
    80004174:	70a2                	ld	ra,40(sp)
    80004176:	7402                	ld	s0,32(sp)
    80004178:	64e2                	ld	s1,24(sp)
    8000417a:	6942                	ld	s2,16(sp)
    8000417c:	69a2                	ld	s3,8(sp)
    8000417e:	6a02                	ld	s4,0(sp)
    80004180:	6145                	add	sp,sp,48
    80004182:	8082                	ret
  return -1;
    80004184:	557d                	li	a0,-1
    80004186:	b7fd                	j	80004174 <pipealloc+0xae>

0000000080004188 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004188:	1101                	add	sp,sp,-32
    8000418a:	ec06                	sd	ra,24(sp)
    8000418c:	e822                	sd	s0,16(sp)
    8000418e:	e426                	sd	s1,8(sp)
    80004190:	e04a                	sd	s2,0(sp)
    80004192:	1000                	add	s0,sp,32
    80004194:	84aa                	mv	s1,a0
    80004196:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004198:	a09fc0ef          	jal	80000ba0 <acquire>
  if(writable){
    8000419c:	02090763          	beqz	s2,800041ca <pipeclose+0x42>
    pi->writeopen = 0;
    800041a0:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800041a4:	21848513          	add	a0,s1,536
    800041a8:	ca1fd0ef          	jal	80001e48 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    800041ac:	2204b783          	ld	a5,544(s1)
    800041b0:	e785                	bnez	a5,800041d8 <pipeclose+0x50>
    release(&pi->lock);
    800041b2:	8526                	mv	a0,s1
    800041b4:	a85fc0ef          	jal	80000c38 <release>
    kfree((char*)pi);
    800041b8:	8526                	mv	a0,s1
    800041ba:	835fc0ef          	jal	800009ee <kfree>
  } else
    release(&pi->lock);
}
    800041be:	60e2                	ld	ra,24(sp)
    800041c0:	6442                	ld	s0,16(sp)
    800041c2:	64a2                	ld	s1,8(sp)
    800041c4:	6902                	ld	s2,0(sp)
    800041c6:	6105                	add	sp,sp,32
    800041c8:	8082                	ret
    pi->readopen = 0;
    800041ca:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    800041ce:	21c48513          	add	a0,s1,540
    800041d2:	c77fd0ef          	jal	80001e48 <wakeup>
    800041d6:	bfd9                	j	800041ac <pipeclose+0x24>
    release(&pi->lock);
    800041d8:	8526                	mv	a0,s1
    800041da:	a5ffc0ef          	jal	80000c38 <release>
}
    800041de:	b7c5                	j	800041be <pipeclose+0x36>

00000000800041e0 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    800041e0:	711d                	add	sp,sp,-96
    800041e2:	ec86                	sd	ra,88(sp)
    800041e4:	e8a2                	sd	s0,80(sp)
    800041e6:	e4a6                	sd	s1,72(sp)
    800041e8:	e0ca                	sd	s2,64(sp)
    800041ea:	fc4e                	sd	s3,56(sp)
    800041ec:	f852                	sd	s4,48(sp)
    800041ee:	f456                	sd	s5,40(sp)
    800041f0:	f05a                	sd	s6,32(sp)
    800041f2:	ec5e                	sd	s7,24(sp)
    800041f4:	e862                	sd	s8,16(sp)
    800041f6:	1080                	add	s0,sp,96
    800041f8:	84aa                	mv	s1,a0
    800041fa:	8aae                	mv	s5,a1
    800041fc:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    800041fe:	e32fd0ef          	jal	80001830 <myproc>
    80004202:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004204:	8526                	mv	a0,s1
    80004206:	99bfc0ef          	jal	80000ba0 <acquire>
  while(i < n){
    8000420a:	09405c63          	blez	s4,800042a2 <pipewrite+0xc2>
  int i = 0;
    8000420e:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004210:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004212:	21848c13          	add	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004216:	21c48b93          	add	s7,s1,540
    8000421a:	a81d                	j	80004250 <pipewrite+0x70>
      release(&pi->lock);
    8000421c:	8526                	mv	a0,s1
    8000421e:	a1bfc0ef          	jal	80000c38 <release>
      return -1;
    80004222:	597d                	li	s2,-1
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004224:	854a                	mv	a0,s2
    80004226:	60e6                	ld	ra,88(sp)
    80004228:	6446                	ld	s0,80(sp)
    8000422a:	64a6                	ld	s1,72(sp)
    8000422c:	6906                	ld	s2,64(sp)
    8000422e:	79e2                	ld	s3,56(sp)
    80004230:	7a42                	ld	s4,48(sp)
    80004232:	7aa2                	ld	s5,40(sp)
    80004234:	7b02                	ld	s6,32(sp)
    80004236:	6be2                	ld	s7,24(sp)
    80004238:	6c42                	ld	s8,16(sp)
    8000423a:	6125                	add	sp,sp,96
    8000423c:	8082                	ret
      wakeup(&pi->nread);
    8000423e:	8562                	mv	a0,s8
    80004240:	c09fd0ef          	jal	80001e48 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004244:	85a6                	mv	a1,s1
    80004246:	855e                	mv	a0,s7
    80004248:	bb5fd0ef          	jal	80001dfc <sleep>
  while(i < n){
    8000424c:	05495c63          	bge	s2,s4,800042a4 <pipewrite+0xc4>
    if(pi->readopen == 0 || killed(pr)){
    80004250:	2204a783          	lw	a5,544(s1)
    80004254:	d7e1                	beqz	a5,8000421c <pipewrite+0x3c>
    80004256:	854e                	mv	a0,s3
    80004258:	dddfd0ef          	jal	80002034 <killed>
    8000425c:	f161                	bnez	a0,8000421c <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    8000425e:	2184a783          	lw	a5,536(s1)
    80004262:	21c4a703          	lw	a4,540(s1)
    80004266:	2007879b          	addw	a5,a5,512
    8000426a:	fcf70ae3          	beq	a4,a5,8000423e <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    8000426e:	4685                	li	a3,1
    80004270:	01590633          	add	a2,s2,s5
    80004274:	faf40593          	add	a1,s0,-81
    80004278:	0509b503          	ld	a0,80(s3)
    8000427c:	b24fd0ef          	jal	800015a0 <copyin>
    80004280:	03650263          	beq	a0,s6,800042a4 <pipewrite+0xc4>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004284:	21c4a783          	lw	a5,540(s1)
    80004288:	0017871b          	addw	a4,a5,1
    8000428c:	20e4ae23          	sw	a4,540(s1)
    80004290:	1ff7f793          	and	a5,a5,511
    80004294:	97a6                	add	a5,a5,s1
    80004296:	faf44703          	lbu	a4,-81(s0)
    8000429a:	00e78c23          	sb	a4,24(a5)
      i++;
    8000429e:	2905                	addw	s2,s2,1
    800042a0:	b775                	j	8000424c <pipewrite+0x6c>
  int i = 0;
    800042a2:	4901                	li	s2,0
  wakeup(&pi->nread);
    800042a4:	21848513          	add	a0,s1,536
    800042a8:	ba1fd0ef          	jal	80001e48 <wakeup>
  release(&pi->lock);
    800042ac:	8526                	mv	a0,s1
    800042ae:	98bfc0ef          	jal	80000c38 <release>
  return i;
    800042b2:	bf8d                	j	80004224 <pipewrite+0x44>

00000000800042b4 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    800042b4:	715d                	add	sp,sp,-80
    800042b6:	e486                	sd	ra,72(sp)
    800042b8:	e0a2                	sd	s0,64(sp)
    800042ba:	fc26                	sd	s1,56(sp)
    800042bc:	f84a                	sd	s2,48(sp)
    800042be:	f44e                	sd	s3,40(sp)
    800042c0:	f052                	sd	s4,32(sp)
    800042c2:	ec56                	sd	s5,24(sp)
    800042c4:	e85a                	sd	s6,16(sp)
    800042c6:	0880                	add	s0,sp,80
    800042c8:	84aa                	mv	s1,a0
    800042ca:	892e                	mv	s2,a1
    800042cc:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    800042ce:	d62fd0ef          	jal	80001830 <myproc>
    800042d2:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    800042d4:	8526                	mv	a0,s1
    800042d6:	8cbfc0ef          	jal	80000ba0 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800042da:	2184a703          	lw	a4,536(s1)
    800042de:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800042e2:	21848993          	add	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800042e6:	02f71363          	bne	a4,a5,8000430c <piperead+0x58>
    800042ea:	2244a783          	lw	a5,548(s1)
    800042ee:	cf99                	beqz	a5,8000430c <piperead+0x58>
    if(killed(pr)){
    800042f0:	8552                	mv	a0,s4
    800042f2:	d43fd0ef          	jal	80002034 <killed>
    800042f6:	e149                	bnez	a0,80004378 <piperead+0xc4>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800042f8:	85a6                	mv	a1,s1
    800042fa:	854e                	mv	a0,s3
    800042fc:	b01fd0ef          	jal	80001dfc <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004300:	2184a703          	lw	a4,536(s1)
    80004304:	21c4a783          	lw	a5,540(s1)
    80004308:	fef701e3          	beq	a4,a5,800042ea <piperead+0x36>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000430c:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    8000430e:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004310:	05505263          	blez	s5,80004354 <piperead+0xa0>
    if(pi->nread == pi->nwrite)
    80004314:	2184a783          	lw	a5,536(s1)
    80004318:	21c4a703          	lw	a4,540(s1)
    8000431c:	02f70c63          	beq	a4,a5,80004354 <piperead+0xa0>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80004320:	0017871b          	addw	a4,a5,1
    80004324:	20e4ac23          	sw	a4,536(s1)
    80004328:	1ff7f793          	and	a5,a5,511
    8000432c:	97a6                	add	a5,a5,s1
    8000432e:	0187c783          	lbu	a5,24(a5)
    80004332:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004336:	4685                	li	a3,1
    80004338:	fbf40613          	add	a2,s0,-65
    8000433c:	85ca                	mv	a1,s2
    8000433e:	050a3503          	ld	a0,80(s4)
    80004342:	9a6fd0ef          	jal	800014e8 <copyout>
    80004346:	01650763          	beq	a0,s6,80004354 <piperead+0xa0>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000434a:	2985                	addw	s3,s3,1
    8000434c:	0905                	add	s2,s2,1
    8000434e:	fd3a93e3          	bne	s5,s3,80004314 <piperead+0x60>
    80004352:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004354:	21c48513          	add	a0,s1,540
    80004358:	af1fd0ef          	jal	80001e48 <wakeup>
  release(&pi->lock);
    8000435c:	8526                	mv	a0,s1
    8000435e:	8dbfc0ef          	jal	80000c38 <release>
  return i;
}
    80004362:	854e                	mv	a0,s3
    80004364:	60a6                	ld	ra,72(sp)
    80004366:	6406                	ld	s0,64(sp)
    80004368:	74e2                	ld	s1,56(sp)
    8000436a:	7942                	ld	s2,48(sp)
    8000436c:	79a2                	ld	s3,40(sp)
    8000436e:	7a02                	ld	s4,32(sp)
    80004370:	6ae2                	ld	s5,24(sp)
    80004372:	6b42                	ld	s6,16(sp)
    80004374:	6161                	add	sp,sp,80
    80004376:	8082                	ret
      release(&pi->lock);
    80004378:	8526                	mv	a0,s1
    8000437a:	8bffc0ef          	jal	80000c38 <release>
      return -1;
    8000437e:	59fd                	li	s3,-1
    80004380:	b7cd                	j	80004362 <piperead+0xae>

0000000080004382 <flags2perm>:
#include "elf.h"

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

int flags2perm(int flags)
{
    80004382:	1141                	add	sp,sp,-16
    80004384:	e422                	sd	s0,8(sp)
    80004386:	0800                	add	s0,sp,16
    80004388:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    8000438a:	8905                	and	a0,a0,1
    8000438c:	050e                	sll	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    8000438e:	8b89                	and	a5,a5,2
    80004390:	c399                	beqz	a5,80004396 <flags2perm+0x14>
      perm |= PTE_W;
    80004392:	00456513          	or	a0,a0,4
    return perm;
}
    80004396:	6422                	ld	s0,8(sp)
    80004398:	0141                	add	sp,sp,16
    8000439a:	8082                	ret

000000008000439c <exec>:

int
exec(char *path, char **argv)
{
    8000439c:	df010113          	add	sp,sp,-528
    800043a0:	20113423          	sd	ra,520(sp)
    800043a4:	20813023          	sd	s0,512(sp)
    800043a8:	ffa6                	sd	s1,504(sp)
    800043aa:	fbca                	sd	s2,496(sp)
    800043ac:	f7ce                	sd	s3,488(sp)
    800043ae:	f3d2                	sd	s4,480(sp)
    800043b0:	efd6                	sd	s5,472(sp)
    800043b2:	ebda                	sd	s6,464(sp)
    800043b4:	e7de                	sd	s7,456(sp)
    800043b6:	e3e2                	sd	s8,448(sp)
    800043b8:	ff66                	sd	s9,440(sp)
    800043ba:	fb6a                	sd	s10,432(sp)
    800043bc:	f76e                	sd	s11,424(sp)
    800043be:	0c00                	add	s0,sp,528
    800043c0:	892a                	mv	s2,a0
    800043c2:	dea43c23          	sd	a0,-520(s0)
    800043c6:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    800043ca:	c66fd0ef          	jal	80001830 <myproc>
    800043ce:	84aa                	mv	s1,a0

  begin_op();
    800043d0:	e1aff0ef          	jal	800039ea <begin_op>

  if((ip = namei(path)) == 0){
    800043d4:	854a                	mv	a0,s2
    800043d6:	c58ff0ef          	jal	8000382e <namei>
    800043da:	c12d                	beqz	a0,8000443c <exec+0xa0>
    800043dc:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    800043de:	d9ffe0ef          	jal	8000317c <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    800043e2:	04000713          	li	a4,64
    800043e6:	4681                	li	a3,0
    800043e8:	e5040613          	add	a2,s0,-432
    800043ec:	4581                	li	a1,0
    800043ee:	8552                	mv	a0,s4
    800043f0:	fddfe0ef          	jal	800033cc <readi>
    800043f4:	04000793          	li	a5,64
    800043f8:	00f51a63          	bne	a0,a5,8000440c <exec+0x70>
    goto bad;

  if(elf.magic != ELF_MAGIC)
    800043fc:	e5042703          	lw	a4,-432(s0)
    80004400:	464c47b7          	lui	a5,0x464c4
    80004404:	57f78793          	add	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004408:	02f70e63          	beq	a4,a5,80004444 <exec+0xa8>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    8000440c:	8552                	mv	a0,s4
    8000440e:	f75fe0ef          	jal	80003382 <iunlockput>
    end_op();
    80004412:	e42ff0ef          	jal	80003a54 <end_op>
  }
  return -1;
    80004416:	557d                	li	a0,-1
}
    80004418:	20813083          	ld	ra,520(sp)
    8000441c:	20013403          	ld	s0,512(sp)
    80004420:	74fe                	ld	s1,504(sp)
    80004422:	795e                	ld	s2,496(sp)
    80004424:	79be                	ld	s3,488(sp)
    80004426:	7a1e                	ld	s4,480(sp)
    80004428:	6afe                	ld	s5,472(sp)
    8000442a:	6b5e                	ld	s6,464(sp)
    8000442c:	6bbe                	ld	s7,456(sp)
    8000442e:	6c1e                	ld	s8,448(sp)
    80004430:	7cfa                	ld	s9,440(sp)
    80004432:	7d5a                	ld	s10,432(sp)
    80004434:	7dba                	ld	s11,424(sp)
    80004436:	21010113          	add	sp,sp,528
    8000443a:	8082                	ret
    end_op();
    8000443c:	e18ff0ef          	jal	80003a54 <end_op>
    return -1;
    80004440:	557d                	li	a0,-1
    80004442:	bfd9                	j	80004418 <exec+0x7c>
  if((pagetable = proc_pagetable(p)) == 0)
    80004444:	8526                	mv	a0,s1
    80004446:	c92fd0ef          	jal	800018d8 <proc_pagetable>
    8000444a:	8b2a                	mv	s6,a0
    8000444c:	d161                	beqz	a0,8000440c <exec+0x70>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000444e:	e7042d03          	lw	s10,-400(s0)
    80004452:	e8845783          	lhu	a5,-376(s0)
    80004456:	0e078863          	beqz	a5,80004546 <exec+0x1aa>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    8000445a:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000445c:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    8000445e:	6c85                	lui	s9,0x1
    80004460:	fffc8793          	add	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004464:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    80004468:	6a85                	lui	s5,0x1
    8000446a:	a085                	j	800044ca <exec+0x12e>
      panic("loadseg: address should exist");
    8000446c:	00003517          	auipc	a0,0x3
    80004470:	2dc50513          	add	a0,a0,732 # 80007748 <syscalls+0x2b8>
    80004474:	aeafc0ef          	jal	8000075e <panic>
    if(sz - i < PGSIZE)
    80004478:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    8000447a:	8726                	mv	a4,s1
    8000447c:	012c06bb          	addw	a3,s8,s2
    80004480:	4581                	li	a1,0
    80004482:	8552                	mv	a0,s4
    80004484:	f49fe0ef          	jal	800033cc <readi>
    80004488:	2501                	sext.w	a0,a0
    8000448a:	20a49a63          	bne	s1,a0,8000469e <exec+0x302>
  for(i = 0; i < sz; i += PGSIZE){
    8000448e:	012a893b          	addw	s2,s5,s2
    80004492:	03397363          	bgeu	s2,s3,800044b8 <exec+0x11c>
    pa = walkaddr(pagetable, va + i);
    80004496:	02091593          	sll	a1,s2,0x20
    8000449a:	9181                	srl	a1,a1,0x20
    8000449c:	95de                	add	a1,a1,s7
    8000449e:	855a                	mv	a0,s6
    800044a0:	ae9fc0ef          	jal	80000f88 <walkaddr>
    800044a4:	862a                	mv	a2,a0
    if(pa == 0)
    800044a6:	d179                	beqz	a0,8000446c <exec+0xd0>
    if(sz - i < PGSIZE)
    800044a8:	412984bb          	subw	s1,s3,s2
    800044ac:	0004879b          	sext.w	a5,s1
    800044b0:	fcfcf4e3          	bgeu	s9,a5,80004478 <exec+0xdc>
    800044b4:	84d6                	mv	s1,s5
    800044b6:	b7c9                	j	80004478 <exec+0xdc>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    800044b8:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800044bc:	2d85                	addw	s11,s11,1
    800044be:	038d0d1b          	addw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    800044c2:	e8845783          	lhu	a5,-376(s0)
    800044c6:	08fdd163          	bge	s11,a5,80004548 <exec+0x1ac>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800044ca:	2d01                	sext.w	s10,s10
    800044cc:	03800713          	li	a4,56
    800044d0:	86ea                	mv	a3,s10
    800044d2:	e1840613          	add	a2,s0,-488
    800044d6:	4581                	li	a1,0
    800044d8:	8552                	mv	a0,s4
    800044da:	ef3fe0ef          	jal	800033cc <readi>
    800044de:	03800793          	li	a5,56
    800044e2:	1af51c63          	bne	a0,a5,8000469a <exec+0x2fe>
    if(ph.type != ELF_PROG_LOAD)
    800044e6:	e1842783          	lw	a5,-488(s0)
    800044ea:	4705                	li	a4,1
    800044ec:	fce798e3          	bne	a5,a4,800044bc <exec+0x120>
    if(ph.memsz < ph.filesz)
    800044f0:	e4043483          	ld	s1,-448(s0)
    800044f4:	e3843783          	ld	a5,-456(s0)
    800044f8:	1af4ec63          	bltu	s1,a5,800046b0 <exec+0x314>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    800044fc:	e2843783          	ld	a5,-472(s0)
    80004500:	94be                	add	s1,s1,a5
    80004502:	1af4ea63          	bltu	s1,a5,800046b6 <exec+0x31a>
    if(ph.vaddr % PGSIZE != 0)
    80004506:	df043703          	ld	a4,-528(s0)
    8000450a:	8ff9                	and	a5,a5,a4
    8000450c:	1a079863          	bnez	a5,800046bc <exec+0x320>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80004510:	e1c42503          	lw	a0,-484(s0)
    80004514:	e6fff0ef          	jal	80004382 <flags2perm>
    80004518:	86aa                	mv	a3,a0
    8000451a:	8626                	mv	a2,s1
    8000451c:	85ca                	mv	a1,s2
    8000451e:	855a                	mv	a0,s6
    80004520:	dc1fc0ef          	jal	800012e0 <uvmalloc>
    80004524:	e0a43423          	sd	a0,-504(s0)
    80004528:	18050d63          	beqz	a0,800046c2 <exec+0x326>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    8000452c:	e2843b83          	ld	s7,-472(s0)
    80004530:	e2042c03          	lw	s8,-480(s0)
    80004534:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80004538:	00098463          	beqz	s3,80004540 <exec+0x1a4>
    8000453c:	4901                	li	s2,0
    8000453e:	bfa1                	j	80004496 <exec+0xfa>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80004540:	e0843903          	ld	s2,-504(s0)
    80004544:	bfa5                	j	800044bc <exec+0x120>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004546:	4901                	li	s2,0
  iunlockput(ip);
    80004548:	8552                	mv	a0,s4
    8000454a:	e39fe0ef          	jal	80003382 <iunlockput>
  end_op();
    8000454e:	d06ff0ef          	jal	80003a54 <end_op>
  p = myproc();
    80004552:	adefd0ef          	jal	80001830 <myproc>
    80004556:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80004558:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    8000455c:	6985                	lui	s3,0x1
    8000455e:	19fd                	add	s3,s3,-1 # fff <_entry-0x7ffff001>
    80004560:	99ca                	add	s3,s3,s2
    80004562:	77fd                	lui	a5,0xfffff
    80004564:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    80004568:	4691                	li	a3,4
    8000456a:	6609                	lui	a2,0x2
    8000456c:	964e                	add	a2,a2,s3
    8000456e:	85ce                	mv	a1,s3
    80004570:	855a                	mv	a0,s6
    80004572:	d6ffc0ef          	jal	800012e0 <uvmalloc>
    80004576:	892a                	mv	s2,a0
    80004578:	e0a43423          	sd	a0,-504(s0)
    8000457c:	e509                	bnez	a0,80004586 <exec+0x1ea>
  if(pagetable)
    8000457e:	e1343423          	sd	s3,-504(s0)
    80004582:	4a01                	li	s4,0
    80004584:	aa29                	j	8000469e <exec+0x302>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    80004586:	75f9                	lui	a1,0xffffe
    80004588:	95aa                	add	a1,a1,a0
    8000458a:	855a                	mv	a0,s6
    8000458c:	f33fc0ef          	jal	800014be <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    80004590:	7bfd                	lui	s7,0xfffff
    80004592:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    80004594:	e0043783          	ld	a5,-512(s0)
    80004598:	6388                	ld	a0,0(a5)
    8000459a:	cd39                	beqz	a0,800045f8 <exec+0x25c>
    8000459c:	e9040993          	add	s3,s0,-368
    800045a0:	f9040c13          	add	s8,s0,-112
    800045a4:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    800045a6:	845fc0ef          	jal	80000dea <strlen>
    800045aa:	0015079b          	addw	a5,a0,1
    800045ae:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    800045b2:	ff07f913          	and	s2,a5,-16
    if(sp < stackbase)
    800045b6:	11796963          	bltu	s2,s7,800046c8 <exec+0x32c>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    800045ba:	e0043d03          	ld	s10,-512(s0)
    800045be:	000d3a03          	ld	s4,0(s10)
    800045c2:	8552                	mv	a0,s4
    800045c4:	827fc0ef          	jal	80000dea <strlen>
    800045c8:	0015069b          	addw	a3,a0,1
    800045cc:	8652                	mv	a2,s4
    800045ce:	85ca                	mv	a1,s2
    800045d0:	855a                	mv	a0,s6
    800045d2:	f17fc0ef          	jal	800014e8 <copyout>
    800045d6:	0e054b63          	bltz	a0,800046cc <exec+0x330>
    ustack[argc] = sp;
    800045da:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    800045de:	0485                	add	s1,s1,1
    800045e0:	008d0793          	add	a5,s10,8
    800045e4:	e0f43023          	sd	a5,-512(s0)
    800045e8:	008d3503          	ld	a0,8(s10)
    800045ec:	c909                	beqz	a0,800045fe <exec+0x262>
    if(argc >= MAXARG)
    800045ee:	09a1                	add	s3,s3,8
    800045f0:	fb899be3          	bne	s3,s8,800045a6 <exec+0x20a>
  ip = 0;
    800045f4:	4a01                	li	s4,0
    800045f6:	a065                	j	8000469e <exec+0x302>
  sp = sz;
    800045f8:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    800045fc:	4481                	li	s1,0
  ustack[argc] = 0;
    800045fe:	00349793          	sll	a5,s1,0x3
    80004602:	f9078793          	add	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffde310>
    80004606:	97a2                	add	a5,a5,s0
    80004608:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    8000460c:	00148693          	add	a3,s1,1
    80004610:	068e                	sll	a3,a3,0x3
    80004612:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004616:	ff097913          	and	s2,s2,-16
  sz = sz1;
    8000461a:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    8000461e:	f77960e3          	bltu	s2,s7,8000457e <exec+0x1e2>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004622:	e9040613          	add	a2,s0,-368
    80004626:	85ca                	mv	a1,s2
    80004628:	855a                	mv	a0,s6
    8000462a:	ebffc0ef          	jal	800014e8 <copyout>
    8000462e:	0a054163          	bltz	a0,800046d0 <exec+0x334>
  p->trapframe->a1 = sp;
    80004632:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    80004636:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    8000463a:	df843783          	ld	a5,-520(s0)
    8000463e:	0007c703          	lbu	a4,0(a5)
    80004642:	cf11                	beqz	a4,8000465e <exec+0x2c2>
    80004644:	0785                	add	a5,a5,1
    if(*s == '/')
    80004646:	02f00693          	li	a3,47
    8000464a:	a039                	j	80004658 <exec+0x2bc>
      last = s+1;
    8000464c:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    80004650:	0785                	add	a5,a5,1
    80004652:	fff7c703          	lbu	a4,-1(a5)
    80004656:	c701                	beqz	a4,8000465e <exec+0x2c2>
    if(*s == '/')
    80004658:	fed71ce3          	bne	a4,a3,80004650 <exec+0x2b4>
    8000465c:	bfc5                	j	8000464c <exec+0x2b0>
  safestrcpy(p->name, last, sizeof(p->name));
    8000465e:	4641                	li	a2,16
    80004660:	df843583          	ld	a1,-520(s0)
    80004664:	158a8513          	add	a0,s5,344
    80004668:	f50fc0ef          	jal	80000db8 <safestrcpy>
  oldpagetable = p->pagetable;
    8000466c:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80004670:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    80004674:	e0843783          	ld	a5,-504(s0)
    80004678:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    8000467c:	058ab783          	ld	a5,88(s5)
    80004680:	e6843703          	ld	a4,-408(s0)
    80004684:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004686:	058ab783          	ld	a5,88(s5)
    8000468a:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    8000468e:	85e6                	mv	a1,s9
    80004690:	accfd0ef          	jal	8000195c <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004694:	0004851b          	sext.w	a0,s1
    80004698:	b341                	j	80004418 <exec+0x7c>
    8000469a:	e1243423          	sd	s2,-504(s0)
    proc_freepagetable(pagetable, sz);
    8000469e:	e0843583          	ld	a1,-504(s0)
    800046a2:	855a                	mv	a0,s6
    800046a4:	ab8fd0ef          	jal	8000195c <proc_freepagetable>
  return -1;
    800046a8:	557d                	li	a0,-1
  if(ip){
    800046aa:	d60a07e3          	beqz	s4,80004418 <exec+0x7c>
    800046ae:	bbb9                	j	8000440c <exec+0x70>
    800046b0:	e1243423          	sd	s2,-504(s0)
    800046b4:	b7ed                	j	8000469e <exec+0x302>
    800046b6:	e1243423          	sd	s2,-504(s0)
    800046ba:	b7d5                	j	8000469e <exec+0x302>
    800046bc:	e1243423          	sd	s2,-504(s0)
    800046c0:	bff9                	j	8000469e <exec+0x302>
    800046c2:	e1243423          	sd	s2,-504(s0)
    800046c6:	bfe1                	j	8000469e <exec+0x302>
  ip = 0;
    800046c8:	4a01                	li	s4,0
    800046ca:	bfd1                	j	8000469e <exec+0x302>
    800046cc:	4a01                	li	s4,0
  if(pagetable)
    800046ce:	bfc1                	j	8000469e <exec+0x302>
  sz = sz1;
    800046d0:	e0843983          	ld	s3,-504(s0)
    800046d4:	b56d                	j	8000457e <exec+0x1e2>

00000000800046d6 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    800046d6:	7179                	add	sp,sp,-48
    800046d8:	f406                	sd	ra,40(sp)
    800046da:	f022                	sd	s0,32(sp)
    800046dc:	ec26                	sd	s1,24(sp)
    800046de:	e84a                	sd	s2,16(sp)
    800046e0:	1800                	add	s0,sp,48
    800046e2:	892e                	mv	s2,a1
    800046e4:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    800046e6:	fdc40593          	add	a1,s0,-36
    800046ea:	ff5fd0ef          	jal	800026de <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    800046ee:	fdc42703          	lw	a4,-36(s0)
    800046f2:	47bd                	li	a5,15
    800046f4:	02e7e963          	bltu	a5,a4,80004726 <argfd+0x50>
    800046f8:	938fd0ef          	jal	80001830 <myproc>
    800046fc:	fdc42703          	lw	a4,-36(s0)
    80004700:	01a70793          	add	a5,a4,26
    80004704:	078e                	sll	a5,a5,0x3
    80004706:	953e                	add	a0,a0,a5
    80004708:	611c                	ld	a5,0(a0)
    8000470a:	c385                	beqz	a5,8000472a <argfd+0x54>
    return -1;
  if(pfd)
    8000470c:	00090463          	beqz	s2,80004714 <argfd+0x3e>
    *pfd = fd;
    80004710:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004714:	4501                	li	a0,0
  if(pf)
    80004716:	c091                	beqz	s1,8000471a <argfd+0x44>
    *pf = f;
    80004718:	e09c                	sd	a5,0(s1)
}
    8000471a:	70a2                	ld	ra,40(sp)
    8000471c:	7402                	ld	s0,32(sp)
    8000471e:	64e2                	ld	s1,24(sp)
    80004720:	6942                	ld	s2,16(sp)
    80004722:	6145                	add	sp,sp,48
    80004724:	8082                	ret
    return -1;
    80004726:	557d                	li	a0,-1
    80004728:	bfcd                	j	8000471a <argfd+0x44>
    8000472a:	557d                	li	a0,-1
    8000472c:	b7fd                	j	8000471a <argfd+0x44>

000000008000472e <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    8000472e:	1101                	add	sp,sp,-32
    80004730:	ec06                	sd	ra,24(sp)
    80004732:	e822                	sd	s0,16(sp)
    80004734:	e426                	sd	s1,8(sp)
    80004736:	1000                	add	s0,sp,32
    80004738:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    8000473a:	8f6fd0ef          	jal	80001830 <myproc>
    8000473e:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004740:	0d050793          	add	a5,a0,208
    80004744:	4501                	li	a0,0
    80004746:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004748:	6398                	ld	a4,0(a5)
    8000474a:	cb19                	beqz	a4,80004760 <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    8000474c:	2505                	addw	a0,a0,1
    8000474e:	07a1                	add	a5,a5,8
    80004750:	fed51ce3          	bne	a0,a3,80004748 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004754:	557d                	li	a0,-1
}
    80004756:	60e2                	ld	ra,24(sp)
    80004758:	6442                	ld	s0,16(sp)
    8000475a:	64a2                	ld	s1,8(sp)
    8000475c:	6105                	add	sp,sp,32
    8000475e:	8082                	ret
      p->ofile[fd] = f;
    80004760:	01a50793          	add	a5,a0,26
    80004764:	078e                	sll	a5,a5,0x3
    80004766:	963e                	add	a2,a2,a5
    80004768:	e204                	sd	s1,0(a2)
      return fd;
    8000476a:	b7f5                	j	80004756 <fdalloc+0x28>

000000008000476c <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    8000476c:	715d                	add	sp,sp,-80
    8000476e:	e486                	sd	ra,72(sp)
    80004770:	e0a2                	sd	s0,64(sp)
    80004772:	fc26                	sd	s1,56(sp)
    80004774:	f84a                	sd	s2,48(sp)
    80004776:	f44e                	sd	s3,40(sp)
    80004778:	f052                	sd	s4,32(sp)
    8000477a:	ec56                	sd	s5,24(sp)
    8000477c:	e85a                	sd	s6,16(sp)
    8000477e:	0880                	add	s0,sp,80
    80004780:	8b2e                	mv	s6,a1
    80004782:	89b2                	mv	s3,a2
    80004784:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004786:	fb040593          	add	a1,s0,-80
    8000478a:	8beff0ef          	jal	80003848 <nameiparent>
    8000478e:	84aa                	mv	s1,a0
    80004790:	10050763          	beqz	a0,8000489e <create+0x132>
    return 0;

  ilock(dp);
    80004794:	9e9fe0ef          	jal	8000317c <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004798:	4601                	li	a2,0
    8000479a:	fb040593          	add	a1,s0,-80
    8000479e:	8526                	mv	a0,s1
    800047a0:	e29fe0ef          	jal	800035c8 <dirlookup>
    800047a4:	8aaa                	mv	s5,a0
    800047a6:	c131                	beqz	a0,800047ea <create+0x7e>
    iunlockput(dp);
    800047a8:	8526                	mv	a0,s1
    800047aa:	bd9fe0ef          	jal	80003382 <iunlockput>
    ilock(ip);
    800047ae:	8556                	mv	a0,s5
    800047b0:	9cdfe0ef          	jal	8000317c <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    800047b4:	4789                	li	a5,2
    800047b6:	02fb1563          	bne	s6,a5,800047e0 <create+0x74>
    800047ba:	044ad783          	lhu	a5,68(s5)
    800047be:	37f9                	addw	a5,a5,-2
    800047c0:	17c2                	sll	a5,a5,0x30
    800047c2:	93c1                	srl	a5,a5,0x30
    800047c4:	4705                	li	a4,1
    800047c6:	00f76d63          	bltu	a4,a5,800047e0 <create+0x74>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    800047ca:	8556                	mv	a0,s5
    800047cc:	60a6                	ld	ra,72(sp)
    800047ce:	6406                	ld	s0,64(sp)
    800047d0:	74e2                	ld	s1,56(sp)
    800047d2:	7942                	ld	s2,48(sp)
    800047d4:	79a2                	ld	s3,40(sp)
    800047d6:	7a02                	ld	s4,32(sp)
    800047d8:	6ae2                	ld	s5,24(sp)
    800047da:	6b42                	ld	s6,16(sp)
    800047dc:	6161                	add	sp,sp,80
    800047de:	8082                	ret
    iunlockput(ip);
    800047e0:	8556                	mv	a0,s5
    800047e2:	ba1fe0ef          	jal	80003382 <iunlockput>
    return 0;
    800047e6:	4a81                	li	s5,0
    800047e8:	b7cd                	j	800047ca <create+0x5e>
  if((ip = ialloc(dp->dev, type)) == 0){
    800047ea:	85da                	mv	a1,s6
    800047ec:	4088                	lw	a0,0(s1)
    800047ee:	82bfe0ef          	jal	80003018 <ialloc>
    800047f2:	8a2a                	mv	s4,a0
    800047f4:	cd0d                	beqz	a0,8000482e <create+0xc2>
  ilock(ip);
    800047f6:	987fe0ef          	jal	8000317c <ilock>
  ip->major = major;
    800047fa:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    800047fe:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80004802:	4905                	li	s2,1
    80004804:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80004808:	8552                	mv	a0,s4
    8000480a:	8bffe0ef          	jal	800030c8 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    8000480e:	032b0563          	beq	s6,s2,80004838 <create+0xcc>
  if(dirlink(dp, name, ip->inum) < 0)
    80004812:	004a2603          	lw	a2,4(s4)
    80004816:	fb040593          	add	a1,s0,-80
    8000481a:	8526                	mv	a0,s1
    8000481c:	f79fe0ef          	jal	80003794 <dirlink>
    80004820:	06054363          	bltz	a0,80004886 <create+0x11a>
  iunlockput(dp);
    80004824:	8526                	mv	a0,s1
    80004826:	b5dfe0ef          	jal	80003382 <iunlockput>
  return ip;
    8000482a:	8ad2                	mv	s5,s4
    8000482c:	bf79                	j	800047ca <create+0x5e>
    iunlockput(dp);
    8000482e:	8526                	mv	a0,s1
    80004830:	b53fe0ef          	jal	80003382 <iunlockput>
    return 0;
    80004834:	8ad2                	mv	s5,s4
    80004836:	bf51                	j	800047ca <create+0x5e>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004838:	004a2603          	lw	a2,4(s4)
    8000483c:	00003597          	auipc	a1,0x3
    80004840:	f2c58593          	add	a1,a1,-212 # 80007768 <syscalls+0x2d8>
    80004844:	8552                	mv	a0,s4
    80004846:	f4ffe0ef          	jal	80003794 <dirlink>
    8000484a:	02054e63          	bltz	a0,80004886 <create+0x11a>
    8000484e:	40d0                	lw	a2,4(s1)
    80004850:	00003597          	auipc	a1,0x3
    80004854:	f2058593          	add	a1,a1,-224 # 80007770 <syscalls+0x2e0>
    80004858:	8552                	mv	a0,s4
    8000485a:	f3bfe0ef          	jal	80003794 <dirlink>
    8000485e:	02054463          	bltz	a0,80004886 <create+0x11a>
  if(dirlink(dp, name, ip->inum) < 0)
    80004862:	004a2603          	lw	a2,4(s4)
    80004866:	fb040593          	add	a1,s0,-80
    8000486a:	8526                	mv	a0,s1
    8000486c:	f29fe0ef          	jal	80003794 <dirlink>
    80004870:	00054b63          	bltz	a0,80004886 <create+0x11a>
    dp->nlink++;  // for ".."
    80004874:	04a4d783          	lhu	a5,74(s1)
    80004878:	2785                	addw	a5,a5,1
    8000487a:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000487e:	8526                	mv	a0,s1
    80004880:	849fe0ef          	jal	800030c8 <iupdate>
    80004884:	b745                	j	80004824 <create+0xb8>
  ip->nlink = 0;
    80004886:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    8000488a:	8552                	mv	a0,s4
    8000488c:	83dfe0ef          	jal	800030c8 <iupdate>
  iunlockput(ip);
    80004890:	8552                	mv	a0,s4
    80004892:	af1fe0ef          	jal	80003382 <iunlockput>
  iunlockput(dp);
    80004896:	8526                	mv	a0,s1
    80004898:	aebfe0ef          	jal	80003382 <iunlockput>
  return 0;
    8000489c:	b73d                	j	800047ca <create+0x5e>
    return 0;
    8000489e:	8aaa                	mv	s5,a0
    800048a0:	b72d                	j	800047ca <create+0x5e>

00000000800048a2 <sys_dup>:
{
    800048a2:	7179                	add	sp,sp,-48
    800048a4:	f406                	sd	ra,40(sp)
    800048a6:	f022                	sd	s0,32(sp)
    800048a8:	ec26                	sd	s1,24(sp)
    800048aa:	e84a                	sd	s2,16(sp)
    800048ac:	1800                	add	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    800048ae:	fd840613          	add	a2,s0,-40
    800048b2:	4581                	li	a1,0
    800048b4:	4501                	li	a0,0
    800048b6:	e21ff0ef          	jal	800046d6 <argfd>
    return -1;
    800048ba:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    800048bc:	00054f63          	bltz	a0,800048da <sys_dup+0x38>
  if((fd=fdalloc(f)) < 0)
    800048c0:	fd843903          	ld	s2,-40(s0)
    800048c4:	854a                	mv	a0,s2
    800048c6:	e69ff0ef          	jal	8000472e <fdalloc>
    800048ca:	84aa                	mv	s1,a0
    return -1;
    800048cc:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    800048ce:	00054663          	bltz	a0,800048da <sys_dup+0x38>
  filedup(f);
    800048d2:	854a                	mv	a0,s2
    800048d4:	ce4ff0ef          	jal	80003db8 <filedup>
  return fd;
    800048d8:	87a6                	mv	a5,s1
}
    800048da:	853e                	mv	a0,a5
    800048dc:	70a2                	ld	ra,40(sp)
    800048de:	7402                	ld	s0,32(sp)
    800048e0:	64e2                	ld	s1,24(sp)
    800048e2:	6942                	ld	s2,16(sp)
    800048e4:	6145                	add	sp,sp,48
    800048e6:	8082                	ret

00000000800048e8 <sys_read>:
{
    800048e8:	7179                	add	sp,sp,-48
    800048ea:	f406                	sd	ra,40(sp)
    800048ec:	f022                	sd	s0,32(sp)
    800048ee:	1800                	add	s0,sp,48
  argaddr(1, &p);
    800048f0:	fd840593          	add	a1,s0,-40
    800048f4:	4505                	li	a0,1
    800048f6:	e05fd0ef          	jal	800026fa <argaddr>
  argint(2, &n);
    800048fa:	fe440593          	add	a1,s0,-28
    800048fe:	4509                	li	a0,2
    80004900:	ddffd0ef          	jal	800026de <argint>
  if(argfd(0, 0, &f) < 0)
    80004904:	fe840613          	add	a2,s0,-24
    80004908:	4581                	li	a1,0
    8000490a:	4501                	li	a0,0
    8000490c:	dcbff0ef          	jal	800046d6 <argfd>
    80004910:	87aa                	mv	a5,a0
    return -1;
    80004912:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004914:	0007ca63          	bltz	a5,80004928 <sys_read+0x40>
  return fileread(f, p, n);
    80004918:	fe442603          	lw	a2,-28(s0)
    8000491c:	fd843583          	ld	a1,-40(s0)
    80004920:	fe843503          	ld	a0,-24(s0)
    80004924:	de0ff0ef          	jal	80003f04 <fileread>
}
    80004928:	70a2                	ld	ra,40(sp)
    8000492a:	7402                	ld	s0,32(sp)
    8000492c:	6145                	add	sp,sp,48
    8000492e:	8082                	ret

0000000080004930 <sys_write>:
{
    80004930:	7179                	add	sp,sp,-48
    80004932:	f406                	sd	ra,40(sp)
    80004934:	f022                	sd	s0,32(sp)
    80004936:	1800                	add	s0,sp,48
  argaddr(1, &p);
    80004938:	fd840593          	add	a1,s0,-40
    8000493c:	4505                	li	a0,1
    8000493e:	dbdfd0ef          	jal	800026fa <argaddr>
  argint(2, &n);
    80004942:	fe440593          	add	a1,s0,-28
    80004946:	4509                	li	a0,2
    80004948:	d97fd0ef          	jal	800026de <argint>
  if(argfd(0, 0, &f) < 0)
    8000494c:	fe840613          	add	a2,s0,-24
    80004950:	4581                	li	a1,0
    80004952:	4501                	li	a0,0
    80004954:	d83ff0ef          	jal	800046d6 <argfd>
    80004958:	87aa                	mv	a5,a0
    return -1;
    8000495a:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    8000495c:	0007ca63          	bltz	a5,80004970 <sys_write+0x40>
  return filewrite(f, p, n);
    80004960:	fe442603          	lw	a2,-28(s0)
    80004964:	fd843583          	ld	a1,-40(s0)
    80004968:	fe843503          	ld	a0,-24(s0)
    8000496c:	e46ff0ef          	jal	80003fb2 <filewrite>
}
    80004970:	70a2                	ld	ra,40(sp)
    80004972:	7402                	ld	s0,32(sp)
    80004974:	6145                	add	sp,sp,48
    80004976:	8082                	ret

0000000080004978 <sys_close>:
{
    80004978:	1101                	add	sp,sp,-32
    8000497a:	ec06                	sd	ra,24(sp)
    8000497c:	e822                	sd	s0,16(sp)
    8000497e:	1000                	add	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004980:	fe040613          	add	a2,s0,-32
    80004984:	fec40593          	add	a1,s0,-20
    80004988:	4501                	li	a0,0
    8000498a:	d4dff0ef          	jal	800046d6 <argfd>
    return -1;
    8000498e:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004990:	02054063          	bltz	a0,800049b0 <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004994:	e9dfc0ef          	jal	80001830 <myproc>
    80004998:	fec42783          	lw	a5,-20(s0)
    8000499c:	07e9                	add	a5,a5,26
    8000499e:	078e                	sll	a5,a5,0x3
    800049a0:	953e                	add	a0,a0,a5
    800049a2:	00053023          	sd	zero,0(a0)
  fileclose(f);
    800049a6:	fe043503          	ld	a0,-32(s0)
    800049aa:	c54ff0ef          	jal	80003dfe <fileclose>
  return 0;
    800049ae:	4781                	li	a5,0
}
    800049b0:	853e                	mv	a0,a5
    800049b2:	60e2                	ld	ra,24(sp)
    800049b4:	6442                	ld	s0,16(sp)
    800049b6:	6105                	add	sp,sp,32
    800049b8:	8082                	ret

00000000800049ba <sys_fstat>:
{
    800049ba:	1101                	add	sp,sp,-32
    800049bc:	ec06                	sd	ra,24(sp)
    800049be:	e822                	sd	s0,16(sp)
    800049c0:	1000                	add	s0,sp,32
  argaddr(1, &st);
    800049c2:	fe040593          	add	a1,s0,-32
    800049c6:	4505                	li	a0,1
    800049c8:	d33fd0ef          	jal	800026fa <argaddr>
  if(argfd(0, 0, &f) < 0)
    800049cc:	fe840613          	add	a2,s0,-24
    800049d0:	4581                	li	a1,0
    800049d2:	4501                	li	a0,0
    800049d4:	d03ff0ef          	jal	800046d6 <argfd>
    800049d8:	87aa                	mv	a5,a0
    return -1;
    800049da:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    800049dc:	0007c863          	bltz	a5,800049ec <sys_fstat+0x32>
  return filestat(f, st);
    800049e0:	fe043583          	ld	a1,-32(s0)
    800049e4:	fe843503          	ld	a0,-24(s0)
    800049e8:	cbeff0ef          	jal	80003ea6 <filestat>
}
    800049ec:	60e2                	ld	ra,24(sp)
    800049ee:	6442                	ld	s0,16(sp)
    800049f0:	6105                	add	sp,sp,32
    800049f2:	8082                	ret

00000000800049f4 <sys_link>:
{
    800049f4:	7169                	add	sp,sp,-304
    800049f6:	f606                	sd	ra,296(sp)
    800049f8:	f222                	sd	s0,288(sp)
    800049fa:	ee26                	sd	s1,280(sp)
    800049fc:	ea4a                	sd	s2,272(sp)
    800049fe:	1a00                	add	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004a00:	08000613          	li	a2,128
    80004a04:	ed040593          	add	a1,s0,-304
    80004a08:	4501                	li	a0,0
    80004a0a:	d0dfd0ef          	jal	80002716 <argstr>
    return -1;
    80004a0e:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004a10:	0c054663          	bltz	a0,80004adc <sys_link+0xe8>
    80004a14:	08000613          	li	a2,128
    80004a18:	f5040593          	add	a1,s0,-176
    80004a1c:	4505                	li	a0,1
    80004a1e:	cf9fd0ef          	jal	80002716 <argstr>
    return -1;
    80004a22:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004a24:	0a054c63          	bltz	a0,80004adc <sys_link+0xe8>
  begin_op();
    80004a28:	fc3fe0ef          	jal	800039ea <begin_op>
  if((ip = namei(old)) == 0){
    80004a2c:	ed040513          	add	a0,s0,-304
    80004a30:	dfffe0ef          	jal	8000382e <namei>
    80004a34:	84aa                	mv	s1,a0
    80004a36:	c525                	beqz	a0,80004a9e <sys_link+0xaa>
  ilock(ip);
    80004a38:	f44fe0ef          	jal	8000317c <ilock>
  if(ip->type == T_DIR){
    80004a3c:	04449703          	lh	a4,68(s1)
    80004a40:	4785                	li	a5,1
    80004a42:	06f70263          	beq	a4,a5,80004aa6 <sys_link+0xb2>
  ip->nlink++;
    80004a46:	04a4d783          	lhu	a5,74(s1)
    80004a4a:	2785                	addw	a5,a5,1
    80004a4c:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004a50:	8526                	mv	a0,s1
    80004a52:	e76fe0ef          	jal	800030c8 <iupdate>
  iunlock(ip);
    80004a56:	8526                	mv	a0,s1
    80004a58:	fcefe0ef          	jal	80003226 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004a5c:	fd040593          	add	a1,s0,-48
    80004a60:	f5040513          	add	a0,s0,-176
    80004a64:	de5fe0ef          	jal	80003848 <nameiparent>
    80004a68:	892a                	mv	s2,a0
    80004a6a:	c921                	beqz	a0,80004aba <sys_link+0xc6>
  ilock(dp);
    80004a6c:	f10fe0ef          	jal	8000317c <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004a70:	00092703          	lw	a4,0(s2)
    80004a74:	409c                	lw	a5,0(s1)
    80004a76:	02f71f63          	bne	a4,a5,80004ab4 <sys_link+0xc0>
    80004a7a:	40d0                	lw	a2,4(s1)
    80004a7c:	fd040593          	add	a1,s0,-48
    80004a80:	854a                	mv	a0,s2
    80004a82:	d13fe0ef          	jal	80003794 <dirlink>
    80004a86:	02054763          	bltz	a0,80004ab4 <sys_link+0xc0>
  iunlockput(dp);
    80004a8a:	854a                	mv	a0,s2
    80004a8c:	8f7fe0ef          	jal	80003382 <iunlockput>
  iput(ip);
    80004a90:	8526                	mv	a0,s1
    80004a92:	869fe0ef          	jal	800032fa <iput>
  end_op();
    80004a96:	fbffe0ef          	jal	80003a54 <end_op>
  return 0;
    80004a9a:	4781                	li	a5,0
    80004a9c:	a081                	j	80004adc <sys_link+0xe8>
    end_op();
    80004a9e:	fb7fe0ef          	jal	80003a54 <end_op>
    return -1;
    80004aa2:	57fd                	li	a5,-1
    80004aa4:	a825                	j	80004adc <sys_link+0xe8>
    iunlockput(ip);
    80004aa6:	8526                	mv	a0,s1
    80004aa8:	8dbfe0ef          	jal	80003382 <iunlockput>
    end_op();
    80004aac:	fa9fe0ef          	jal	80003a54 <end_op>
    return -1;
    80004ab0:	57fd                	li	a5,-1
    80004ab2:	a02d                	j	80004adc <sys_link+0xe8>
    iunlockput(dp);
    80004ab4:	854a                	mv	a0,s2
    80004ab6:	8cdfe0ef          	jal	80003382 <iunlockput>
  ilock(ip);
    80004aba:	8526                	mv	a0,s1
    80004abc:	ec0fe0ef          	jal	8000317c <ilock>
  ip->nlink--;
    80004ac0:	04a4d783          	lhu	a5,74(s1)
    80004ac4:	37fd                	addw	a5,a5,-1
    80004ac6:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004aca:	8526                	mv	a0,s1
    80004acc:	dfcfe0ef          	jal	800030c8 <iupdate>
  iunlockput(ip);
    80004ad0:	8526                	mv	a0,s1
    80004ad2:	8b1fe0ef          	jal	80003382 <iunlockput>
  end_op();
    80004ad6:	f7ffe0ef          	jal	80003a54 <end_op>
  return -1;
    80004ada:	57fd                	li	a5,-1
}
    80004adc:	853e                	mv	a0,a5
    80004ade:	70b2                	ld	ra,296(sp)
    80004ae0:	7412                	ld	s0,288(sp)
    80004ae2:	64f2                	ld	s1,280(sp)
    80004ae4:	6952                	ld	s2,272(sp)
    80004ae6:	6155                	add	sp,sp,304
    80004ae8:	8082                	ret

0000000080004aea <sys_unlink>:
{
    80004aea:	7151                	add	sp,sp,-240
    80004aec:	f586                	sd	ra,232(sp)
    80004aee:	f1a2                	sd	s0,224(sp)
    80004af0:	eda6                	sd	s1,216(sp)
    80004af2:	e9ca                	sd	s2,208(sp)
    80004af4:	e5ce                	sd	s3,200(sp)
    80004af6:	1980                	add	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80004af8:	08000613          	li	a2,128
    80004afc:	f3040593          	add	a1,s0,-208
    80004b00:	4501                	li	a0,0
    80004b02:	c15fd0ef          	jal	80002716 <argstr>
    80004b06:	12054b63          	bltz	a0,80004c3c <sys_unlink+0x152>
  begin_op();
    80004b0a:	ee1fe0ef          	jal	800039ea <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80004b0e:	fb040593          	add	a1,s0,-80
    80004b12:	f3040513          	add	a0,s0,-208
    80004b16:	d33fe0ef          	jal	80003848 <nameiparent>
    80004b1a:	84aa                	mv	s1,a0
    80004b1c:	c54d                	beqz	a0,80004bc6 <sys_unlink+0xdc>
  ilock(dp);
    80004b1e:	e5efe0ef          	jal	8000317c <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80004b22:	00003597          	auipc	a1,0x3
    80004b26:	c4658593          	add	a1,a1,-954 # 80007768 <syscalls+0x2d8>
    80004b2a:	fb040513          	add	a0,s0,-80
    80004b2e:	a85fe0ef          	jal	800035b2 <namecmp>
    80004b32:	10050a63          	beqz	a0,80004c46 <sys_unlink+0x15c>
    80004b36:	00003597          	auipc	a1,0x3
    80004b3a:	c3a58593          	add	a1,a1,-966 # 80007770 <syscalls+0x2e0>
    80004b3e:	fb040513          	add	a0,s0,-80
    80004b42:	a71fe0ef          	jal	800035b2 <namecmp>
    80004b46:	10050063          	beqz	a0,80004c46 <sys_unlink+0x15c>
  if((ip = dirlookup(dp, name, &off)) == 0)
    80004b4a:	f2c40613          	add	a2,s0,-212
    80004b4e:	fb040593          	add	a1,s0,-80
    80004b52:	8526                	mv	a0,s1
    80004b54:	a75fe0ef          	jal	800035c8 <dirlookup>
    80004b58:	892a                	mv	s2,a0
    80004b5a:	0e050663          	beqz	a0,80004c46 <sys_unlink+0x15c>
  ilock(ip);
    80004b5e:	e1efe0ef          	jal	8000317c <ilock>
  if(ip->nlink < 1)
    80004b62:	04a91783          	lh	a5,74(s2)
    80004b66:	06f05463          	blez	a5,80004bce <sys_unlink+0xe4>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80004b6a:	04491703          	lh	a4,68(s2)
    80004b6e:	4785                	li	a5,1
    80004b70:	06f70563          	beq	a4,a5,80004bda <sys_unlink+0xf0>
  memset(&de, 0, sizeof(de));
    80004b74:	4641                	li	a2,16
    80004b76:	4581                	li	a1,0
    80004b78:	fc040513          	add	a0,s0,-64
    80004b7c:	8f8fc0ef          	jal	80000c74 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004b80:	4741                	li	a4,16
    80004b82:	f2c42683          	lw	a3,-212(s0)
    80004b86:	fc040613          	add	a2,s0,-64
    80004b8a:	4581                	li	a1,0
    80004b8c:	8526                	mv	a0,s1
    80004b8e:	923fe0ef          	jal	800034b0 <writei>
    80004b92:	47c1                	li	a5,16
    80004b94:	08f51563          	bne	a0,a5,80004c1e <sys_unlink+0x134>
  if(ip->type == T_DIR){
    80004b98:	04491703          	lh	a4,68(s2)
    80004b9c:	4785                	li	a5,1
    80004b9e:	08f70663          	beq	a4,a5,80004c2a <sys_unlink+0x140>
  iunlockput(dp);
    80004ba2:	8526                	mv	a0,s1
    80004ba4:	fdefe0ef          	jal	80003382 <iunlockput>
  ip->nlink--;
    80004ba8:	04a95783          	lhu	a5,74(s2)
    80004bac:	37fd                	addw	a5,a5,-1
    80004bae:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004bb2:	854a                	mv	a0,s2
    80004bb4:	d14fe0ef          	jal	800030c8 <iupdate>
  iunlockput(ip);
    80004bb8:	854a                	mv	a0,s2
    80004bba:	fc8fe0ef          	jal	80003382 <iunlockput>
  end_op();
    80004bbe:	e97fe0ef          	jal	80003a54 <end_op>
  return 0;
    80004bc2:	4501                	li	a0,0
    80004bc4:	a079                	j	80004c52 <sys_unlink+0x168>
    end_op();
    80004bc6:	e8ffe0ef          	jal	80003a54 <end_op>
    return -1;
    80004bca:	557d                	li	a0,-1
    80004bcc:	a059                	j	80004c52 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    80004bce:	00003517          	auipc	a0,0x3
    80004bd2:	baa50513          	add	a0,a0,-1110 # 80007778 <syscalls+0x2e8>
    80004bd6:	b89fb0ef          	jal	8000075e <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004bda:	04c92703          	lw	a4,76(s2)
    80004bde:	02000793          	li	a5,32
    80004be2:	f8e7f9e3          	bgeu	a5,a4,80004b74 <sys_unlink+0x8a>
    80004be6:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004bea:	4741                	li	a4,16
    80004bec:	86ce                	mv	a3,s3
    80004bee:	f1840613          	add	a2,s0,-232
    80004bf2:	4581                	li	a1,0
    80004bf4:	854a                	mv	a0,s2
    80004bf6:	fd6fe0ef          	jal	800033cc <readi>
    80004bfa:	47c1                	li	a5,16
    80004bfc:	00f51b63          	bne	a0,a5,80004c12 <sys_unlink+0x128>
    if(de.inum != 0)
    80004c00:	f1845783          	lhu	a5,-232(s0)
    80004c04:	ef95                	bnez	a5,80004c40 <sys_unlink+0x156>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004c06:	29c1                	addw	s3,s3,16
    80004c08:	04c92783          	lw	a5,76(s2)
    80004c0c:	fcf9efe3          	bltu	s3,a5,80004bea <sys_unlink+0x100>
    80004c10:	b795                	j	80004b74 <sys_unlink+0x8a>
      panic("isdirempty: readi");
    80004c12:	00003517          	auipc	a0,0x3
    80004c16:	b7e50513          	add	a0,a0,-1154 # 80007790 <syscalls+0x300>
    80004c1a:	b45fb0ef          	jal	8000075e <panic>
    panic("unlink: writei");
    80004c1e:	00003517          	auipc	a0,0x3
    80004c22:	b8a50513          	add	a0,a0,-1142 # 800077a8 <syscalls+0x318>
    80004c26:	b39fb0ef          	jal	8000075e <panic>
    dp->nlink--;
    80004c2a:	04a4d783          	lhu	a5,74(s1)
    80004c2e:	37fd                	addw	a5,a5,-1
    80004c30:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004c34:	8526                	mv	a0,s1
    80004c36:	c92fe0ef          	jal	800030c8 <iupdate>
    80004c3a:	b7a5                	j	80004ba2 <sys_unlink+0xb8>
    return -1;
    80004c3c:	557d                	li	a0,-1
    80004c3e:	a811                	j	80004c52 <sys_unlink+0x168>
    iunlockput(ip);
    80004c40:	854a                	mv	a0,s2
    80004c42:	f40fe0ef          	jal	80003382 <iunlockput>
  iunlockput(dp);
    80004c46:	8526                	mv	a0,s1
    80004c48:	f3afe0ef          	jal	80003382 <iunlockput>
  end_op();
    80004c4c:	e09fe0ef          	jal	80003a54 <end_op>
  return -1;
    80004c50:	557d                	li	a0,-1
}
    80004c52:	70ae                	ld	ra,232(sp)
    80004c54:	740e                	ld	s0,224(sp)
    80004c56:	64ee                	ld	s1,216(sp)
    80004c58:	694e                	ld	s2,208(sp)
    80004c5a:	69ae                	ld	s3,200(sp)
    80004c5c:	616d                	add	sp,sp,240
    80004c5e:	8082                	ret

0000000080004c60 <sys_open>:

uint64
sys_open(void)
{
    80004c60:	7131                	add	sp,sp,-192
    80004c62:	fd06                	sd	ra,184(sp)
    80004c64:	f922                	sd	s0,176(sp)
    80004c66:	f526                	sd	s1,168(sp)
    80004c68:	f14a                	sd	s2,160(sp)
    80004c6a:	ed4e                	sd	s3,152(sp)
    80004c6c:	0180                	add	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80004c6e:	f4c40593          	add	a1,s0,-180
    80004c72:	4505                	li	a0,1
    80004c74:	a6bfd0ef          	jal	800026de <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80004c78:	08000613          	li	a2,128
    80004c7c:	f5040593          	add	a1,s0,-176
    80004c80:	4501                	li	a0,0
    80004c82:	a95fd0ef          	jal	80002716 <argstr>
    80004c86:	87aa                	mv	a5,a0
    return -1;
    80004c88:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80004c8a:	0807cc63          	bltz	a5,80004d22 <sys_open+0xc2>

  begin_op();
    80004c8e:	d5dfe0ef          	jal	800039ea <begin_op>

  if(omode & O_CREATE){
    80004c92:	f4c42783          	lw	a5,-180(s0)
    80004c96:	2007f793          	and	a5,a5,512
    80004c9a:	cfd9                	beqz	a5,80004d38 <sys_open+0xd8>
    ip = create(path, T_FILE, 0, 0);
    80004c9c:	4681                	li	a3,0
    80004c9e:	4601                	li	a2,0
    80004ca0:	4589                	li	a1,2
    80004ca2:	f5040513          	add	a0,s0,-176
    80004ca6:	ac7ff0ef          	jal	8000476c <create>
    80004caa:	84aa                	mv	s1,a0
    if(ip == 0){
    80004cac:	c151                	beqz	a0,80004d30 <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80004cae:	04449703          	lh	a4,68(s1)
    80004cb2:	478d                	li	a5,3
    80004cb4:	00f71763          	bne	a4,a5,80004cc2 <sys_open+0x62>
    80004cb8:	0464d703          	lhu	a4,70(s1)
    80004cbc:	47a5                	li	a5,9
    80004cbe:	0ae7e863          	bltu	a5,a4,80004d6e <sys_open+0x10e>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80004cc2:	898ff0ef          	jal	80003d5a <filealloc>
    80004cc6:	892a                	mv	s2,a0
    80004cc8:	cd4d                	beqz	a0,80004d82 <sys_open+0x122>
    80004cca:	a65ff0ef          	jal	8000472e <fdalloc>
    80004cce:	89aa                	mv	s3,a0
    80004cd0:	0a054663          	bltz	a0,80004d7c <sys_open+0x11c>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80004cd4:	04449703          	lh	a4,68(s1)
    80004cd8:	478d                	li	a5,3
    80004cda:	0af70b63          	beq	a4,a5,80004d90 <sys_open+0x130>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80004cde:	4789                	li	a5,2
    80004ce0:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80004ce4:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80004ce8:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80004cec:	f4c42783          	lw	a5,-180(s0)
    80004cf0:	0017c713          	xor	a4,a5,1
    80004cf4:	8b05                	and	a4,a4,1
    80004cf6:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80004cfa:	0037f713          	and	a4,a5,3
    80004cfe:	00e03733          	snez	a4,a4
    80004d02:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80004d06:	4007f793          	and	a5,a5,1024
    80004d0a:	c791                	beqz	a5,80004d16 <sys_open+0xb6>
    80004d0c:	04449703          	lh	a4,68(s1)
    80004d10:	4789                	li	a5,2
    80004d12:	08f70663          	beq	a4,a5,80004d9e <sys_open+0x13e>
    itrunc(ip);
  }

  iunlock(ip);
    80004d16:	8526                	mv	a0,s1
    80004d18:	d0efe0ef          	jal	80003226 <iunlock>
  end_op();
    80004d1c:	d39fe0ef          	jal	80003a54 <end_op>

  return fd;
    80004d20:	854e                	mv	a0,s3
}
    80004d22:	70ea                	ld	ra,184(sp)
    80004d24:	744a                	ld	s0,176(sp)
    80004d26:	74aa                	ld	s1,168(sp)
    80004d28:	790a                	ld	s2,160(sp)
    80004d2a:	69ea                	ld	s3,152(sp)
    80004d2c:	6129                	add	sp,sp,192
    80004d2e:	8082                	ret
      end_op();
    80004d30:	d25fe0ef          	jal	80003a54 <end_op>
      return -1;
    80004d34:	557d                	li	a0,-1
    80004d36:	b7f5                	j	80004d22 <sys_open+0xc2>
    if((ip = namei(path)) == 0){
    80004d38:	f5040513          	add	a0,s0,-176
    80004d3c:	af3fe0ef          	jal	8000382e <namei>
    80004d40:	84aa                	mv	s1,a0
    80004d42:	c115                	beqz	a0,80004d66 <sys_open+0x106>
    ilock(ip);
    80004d44:	c38fe0ef          	jal	8000317c <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80004d48:	04449703          	lh	a4,68(s1)
    80004d4c:	4785                	li	a5,1
    80004d4e:	f6f710e3          	bne	a4,a5,80004cae <sys_open+0x4e>
    80004d52:	f4c42783          	lw	a5,-180(s0)
    80004d56:	d7b5                	beqz	a5,80004cc2 <sys_open+0x62>
      iunlockput(ip);
    80004d58:	8526                	mv	a0,s1
    80004d5a:	e28fe0ef          	jal	80003382 <iunlockput>
      end_op();
    80004d5e:	cf7fe0ef          	jal	80003a54 <end_op>
      return -1;
    80004d62:	557d                	li	a0,-1
    80004d64:	bf7d                	j	80004d22 <sys_open+0xc2>
      end_op();
    80004d66:	ceffe0ef          	jal	80003a54 <end_op>
      return -1;
    80004d6a:	557d                	li	a0,-1
    80004d6c:	bf5d                	j	80004d22 <sys_open+0xc2>
    iunlockput(ip);
    80004d6e:	8526                	mv	a0,s1
    80004d70:	e12fe0ef          	jal	80003382 <iunlockput>
    end_op();
    80004d74:	ce1fe0ef          	jal	80003a54 <end_op>
    return -1;
    80004d78:	557d                	li	a0,-1
    80004d7a:	b765                	j	80004d22 <sys_open+0xc2>
      fileclose(f);
    80004d7c:	854a                	mv	a0,s2
    80004d7e:	880ff0ef          	jal	80003dfe <fileclose>
    iunlockput(ip);
    80004d82:	8526                	mv	a0,s1
    80004d84:	dfefe0ef          	jal	80003382 <iunlockput>
    end_op();
    80004d88:	ccdfe0ef          	jal	80003a54 <end_op>
    return -1;
    80004d8c:	557d                	li	a0,-1
    80004d8e:	bf51                	j	80004d22 <sys_open+0xc2>
    f->type = FD_DEVICE;
    80004d90:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80004d94:	04649783          	lh	a5,70(s1)
    80004d98:	02f91223          	sh	a5,36(s2)
    80004d9c:	b7b1                	j	80004ce8 <sys_open+0x88>
    itrunc(ip);
    80004d9e:	8526                	mv	a0,s1
    80004da0:	cc6fe0ef          	jal	80003266 <itrunc>
    80004da4:	bf8d                	j	80004d16 <sys_open+0xb6>

0000000080004da6 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80004da6:	7175                	add	sp,sp,-144
    80004da8:	e506                	sd	ra,136(sp)
    80004daa:	e122                	sd	s0,128(sp)
    80004dac:	0900                	add	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80004dae:	c3dfe0ef          	jal	800039ea <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80004db2:	08000613          	li	a2,128
    80004db6:	f7040593          	add	a1,s0,-144
    80004dba:	4501                	li	a0,0
    80004dbc:	95bfd0ef          	jal	80002716 <argstr>
    80004dc0:	02054363          	bltz	a0,80004de6 <sys_mkdir+0x40>
    80004dc4:	4681                	li	a3,0
    80004dc6:	4601                	li	a2,0
    80004dc8:	4585                	li	a1,1
    80004dca:	f7040513          	add	a0,s0,-144
    80004dce:	99fff0ef          	jal	8000476c <create>
    80004dd2:	c911                	beqz	a0,80004de6 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80004dd4:	daefe0ef          	jal	80003382 <iunlockput>
  end_op();
    80004dd8:	c7dfe0ef          	jal	80003a54 <end_op>
  return 0;
    80004ddc:	4501                	li	a0,0
}
    80004dde:	60aa                	ld	ra,136(sp)
    80004de0:	640a                	ld	s0,128(sp)
    80004de2:	6149                	add	sp,sp,144
    80004de4:	8082                	ret
    end_op();
    80004de6:	c6ffe0ef          	jal	80003a54 <end_op>
    return -1;
    80004dea:	557d                	li	a0,-1
    80004dec:	bfcd                	j	80004dde <sys_mkdir+0x38>

0000000080004dee <sys_mknod>:

uint64
sys_mknod(void)
{
    80004dee:	7135                	add	sp,sp,-160
    80004df0:	ed06                	sd	ra,152(sp)
    80004df2:	e922                	sd	s0,144(sp)
    80004df4:	1100                	add	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80004df6:	bf5fe0ef          	jal	800039ea <begin_op>
  argint(1, &major);
    80004dfa:	f6c40593          	add	a1,s0,-148
    80004dfe:	4505                	li	a0,1
    80004e00:	8dffd0ef          	jal	800026de <argint>
  argint(2, &minor);
    80004e04:	f6840593          	add	a1,s0,-152
    80004e08:	4509                	li	a0,2
    80004e0a:	8d5fd0ef          	jal	800026de <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80004e0e:	08000613          	li	a2,128
    80004e12:	f7040593          	add	a1,s0,-144
    80004e16:	4501                	li	a0,0
    80004e18:	8fffd0ef          	jal	80002716 <argstr>
    80004e1c:	02054563          	bltz	a0,80004e46 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80004e20:	f6841683          	lh	a3,-152(s0)
    80004e24:	f6c41603          	lh	a2,-148(s0)
    80004e28:	458d                	li	a1,3
    80004e2a:	f7040513          	add	a0,s0,-144
    80004e2e:	93fff0ef          	jal	8000476c <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80004e32:	c911                	beqz	a0,80004e46 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80004e34:	d4efe0ef          	jal	80003382 <iunlockput>
  end_op();
    80004e38:	c1dfe0ef          	jal	80003a54 <end_op>
  return 0;
    80004e3c:	4501                	li	a0,0
}
    80004e3e:	60ea                	ld	ra,152(sp)
    80004e40:	644a                	ld	s0,144(sp)
    80004e42:	610d                	add	sp,sp,160
    80004e44:	8082                	ret
    end_op();
    80004e46:	c0ffe0ef          	jal	80003a54 <end_op>
    return -1;
    80004e4a:	557d                	li	a0,-1
    80004e4c:	bfcd                	j	80004e3e <sys_mknod+0x50>

0000000080004e4e <sys_chdir>:

uint64
sys_chdir(void)
{
    80004e4e:	7135                	add	sp,sp,-160
    80004e50:	ed06                	sd	ra,152(sp)
    80004e52:	e922                	sd	s0,144(sp)
    80004e54:	e526                	sd	s1,136(sp)
    80004e56:	e14a                	sd	s2,128(sp)
    80004e58:	1100                	add	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80004e5a:	9d7fc0ef          	jal	80001830 <myproc>
    80004e5e:	892a                	mv	s2,a0
  
  begin_op();
    80004e60:	b8bfe0ef          	jal	800039ea <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80004e64:	08000613          	li	a2,128
    80004e68:	f6040593          	add	a1,s0,-160
    80004e6c:	4501                	li	a0,0
    80004e6e:	8a9fd0ef          	jal	80002716 <argstr>
    80004e72:	04054163          	bltz	a0,80004eb4 <sys_chdir+0x66>
    80004e76:	f6040513          	add	a0,s0,-160
    80004e7a:	9b5fe0ef          	jal	8000382e <namei>
    80004e7e:	84aa                	mv	s1,a0
    80004e80:	c915                	beqz	a0,80004eb4 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80004e82:	afafe0ef          	jal	8000317c <ilock>
  if(ip->type != T_DIR){
    80004e86:	04449703          	lh	a4,68(s1)
    80004e8a:	4785                	li	a5,1
    80004e8c:	02f71863          	bne	a4,a5,80004ebc <sys_chdir+0x6e>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80004e90:	8526                	mv	a0,s1
    80004e92:	b94fe0ef          	jal	80003226 <iunlock>
  iput(p->cwd);
    80004e96:	15093503          	ld	a0,336(s2)
    80004e9a:	c60fe0ef          	jal	800032fa <iput>
  end_op();
    80004e9e:	bb7fe0ef          	jal	80003a54 <end_op>
  p->cwd = ip;
    80004ea2:	14993823          	sd	s1,336(s2)
  return 0;
    80004ea6:	4501                	li	a0,0
}
    80004ea8:	60ea                	ld	ra,152(sp)
    80004eaa:	644a                	ld	s0,144(sp)
    80004eac:	64aa                	ld	s1,136(sp)
    80004eae:	690a                	ld	s2,128(sp)
    80004eb0:	610d                	add	sp,sp,160
    80004eb2:	8082                	ret
    end_op();
    80004eb4:	ba1fe0ef          	jal	80003a54 <end_op>
    return -1;
    80004eb8:	557d                	li	a0,-1
    80004eba:	b7fd                	j	80004ea8 <sys_chdir+0x5a>
    iunlockput(ip);
    80004ebc:	8526                	mv	a0,s1
    80004ebe:	cc4fe0ef          	jal	80003382 <iunlockput>
    end_op();
    80004ec2:	b93fe0ef          	jal	80003a54 <end_op>
    return -1;
    80004ec6:	557d                	li	a0,-1
    80004ec8:	b7c5                	j	80004ea8 <sys_chdir+0x5a>

0000000080004eca <sys_exec>:

uint64
sys_exec(void)
{
    80004eca:	7121                	add	sp,sp,-448
    80004ecc:	ff06                	sd	ra,440(sp)
    80004ece:	fb22                	sd	s0,432(sp)
    80004ed0:	f726                	sd	s1,424(sp)
    80004ed2:	f34a                	sd	s2,416(sp)
    80004ed4:	ef4e                	sd	s3,408(sp)
    80004ed6:	eb52                	sd	s4,400(sp)
    80004ed8:	0380                	add	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80004eda:	e4840593          	add	a1,s0,-440
    80004ede:	4505                	li	a0,1
    80004ee0:	81bfd0ef          	jal	800026fa <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80004ee4:	08000613          	li	a2,128
    80004ee8:	f5040593          	add	a1,s0,-176
    80004eec:	4501                	li	a0,0
    80004eee:	829fd0ef          	jal	80002716 <argstr>
    80004ef2:	87aa                	mv	a5,a0
    return -1;
    80004ef4:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    80004ef6:	0a07c463          	bltz	a5,80004f9e <sys_exec+0xd4>
  }
  memset(argv, 0, sizeof(argv));
    80004efa:	10000613          	li	a2,256
    80004efe:	4581                	li	a1,0
    80004f00:	e5040513          	add	a0,s0,-432
    80004f04:	d71fb0ef          	jal	80000c74 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80004f08:	e5040493          	add	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    80004f0c:	89a6                	mv	s3,s1
    80004f0e:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80004f10:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80004f14:	00391513          	sll	a0,s2,0x3
    80004f18:	e4040593          	add	a1,s0,-448
    80004f1c:	e4843783          	ld	a5,-440(s0)
    80004f20:	953e                	add	a0,a0,a5
    80004f22:	f32fd0ef          	jal	80002654 <fetchaddr>
    80004f26:	02054663          	bltz	a0,80004f52 <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    80004f2a:	e4043783          	ld	a5,-448(s0)
    80004f2e:	cf8d                	beqz	a5,80004f68 <sys_exec+0x9e>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80004f30:	ba1fb0ef          	jal	80000ad0 <kalloc>
    80004f34:	85aa                	mv	a1,a0
    80004f36:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80004f3a:	cd01                	beqz	a0,80004f52 <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80004f3c:	6605                	lui	a2,0x1
    80004f3e:	e4043503          	ld	a0,-448(s0)
    80004f42:	f5cfd0ef          	jal	8000269e <fetchstr>
    80004f46:	00054663          	bltz	a0,80004f52 <sys_exec+0x88>
    if(i >= NELEM(argv)){
    80004f4a:	0905                	add	s2,s2,1
    80004f4c:	09a1                	add	s3,s3,8
    80004f4e:	fd4913e3          	bne	s2,s4,80004f14 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004f52:	f5040913          	add	s2,s0,-176
    80004f56:	6088                	ld	a0,0(s1)
    80004f58:	c131                	beqz	a0,80004f9c <sys_exec+0xd2>
    kfree(argv[i]);
    80004f5a:	a95fb0ef          	jal	800009ee <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004f5e:	04a1                	add	s1,s1,8
    80004f60:	ff249be3          	bne	s1,s2,80004f56 <sys_exec+0x8c>
  return -1;
    80004f64:	557d                	li	a0,-1
    80004f66:	a825                	j	80004f9e <sys_exec+0xd4>
      argv[i] = 0;
    80004f68:	0009079b          	sext.w	a5,s2
    80004f6c:	078e                	sll	a5,a5,0x3
    80004f6e:	fd078793          	add	a5,a5,-48
    80004f72:	97a2                	add	a5,a5,s0
    80004f74:	e807b023          	sd	zero,-384(a5)
  int ret = exec(path, argv);
    80004f78:	e5040593          	add	a1,s0,-432
    80004f7c:	f5040513          	add	a0,s0,-176
    80004f80:	c1cff0ef          	jal	8000439c <exec>
    80004f84:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004f86:	f5040993          	add	s3,s0,-176
    80004f8a:	6088                	ld	a0,0(s1)
    80004f8c:	c511                	beqz	a0,80004f98 <sys_exec+0xce>
    kfree(argv[i]);
    80004f8e:	a61fb0ef          	jal	800009ee <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004f92:	04a1                	add	s1,s1,8
    80004f94:	ff349be3          	bne	s1,s3,80004f8a <sys_exec+0xc0>
  return ret;
    80004f98:	854a                	mv	a0,s2
    80004f9a:	a011                	j	80004f9e <sys_exec+0xd4>
  return -1;
    80004f9c:	557d                	li	a0,-1
}
    80004f9e:	70fa                	ld	ra,440(sp)
    80004fa0:	745a                	ld	s0,432(sp)
    80004fa2:	74ba                	ld	s1,424(sp)
    80004fa4:	791a                	ld	s2,416(sp)
    80004fa6:	69fa                	ld	s3,408(sp)
    80004fa8:	6a5a                	ld	s4,400(sp)
    80004faa:	6139                	add	sp,sp,448
    80004fac:	8082                	ret

0000000080004fae <sys_pipe>:

uint64
sys_pipe(void)
{
    80004fae:	7139                	add	sp,sp,-64
    80004fb0:	fc06                	sd	ra,56(sp)
    80004fb2:	f822                	sd	s0,48(sp)
    80004fb4:	f426                	sd	s1,40(sp)
    80004fb6:	0080                	add	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80004fb8:	879fc0ef          	jal	80001830 <myproc>
    80004fbc:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80004fbe:	fd840593          	add	a1,s0,-40
    80004fc2:	4501                	li	a0,0
    80004fc4:	f36fd0ef          	jal	800026fa <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80004fc8:	fc840593          	add	a1,s0,-56
    80004fcc:	fd040513          	add	a0,s0,-48
    80004fd0:	8f6ff0ef          	jal	800040c6 <pipealloc>
    return -1;
    80004fd4:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80004fd6:	0a054463          	bltz	a0,8000507e <sys_pipe+0xd0>
  fd0 = -1;
    80004fda:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80004fde:	fd043503          	ld	a0,-48(s0)
    80004fe2:	f4cff0ef          	jal	8000472e <fdalloc>
    80004fe6:	fca42223          	sw	a0,-60(s0)
    80004fea:	08054163          	bltz	a0,8000506c <sys_pipe+0xbe>
    80004fee:	fc843503          	ld	a0,-56(s0)
    80004ff2:	f3cff0ef          	jal	8000472e <fdalloc>
    80004ff6:	fca42023          	sw	a0,-64(s0)
    80004ffa:	06054063          	bltz	a0,8000505a <sys_pipe+0xac>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80004ffe:	4691                	li	a3,4
    80005000:	fc440613          	add	a2,s0,-60
    80005004:	fd843583          	ld	a1,-40(s0)
    80005008:	68a8                	ld	a0,80(s1)
    8000500a:	cdefc0ef          	jal	800014e8 <copyout>
    8000500e:	00054e63          	bltz	a0,8000502a <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005012:	4691                	li	a3,4
    80005014:	fc040613          	add	a2,s0,-64
    80005018:	fd843583          	ld	a1,-40(s0)
    8000501c:	0591                	add	a1,a1,4
    8000501e:	68a8                	ld	a0,80(s1)
    80005020:	cc8fc0ef          	jal	800014e8 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005024:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005026:	04055c63          	bgez	a0,8000507e <sys_pipe+0xd0>
    p->ofile[fd0] = 0;
    8000502a:	fc442783          	lw	a5,-60(s0)
    8000502e:	07e9                	add	a5,a5,26
    80005030:	078e                	sll	a5,a5,0x3
    80005032:	97a6                	add	a5,a5,s1
    80005034:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005038:	fc042783          	lw	a5,-64(s0)
    8000503c:	07e9                	add	a5,a5,26
    8000503e:	078e                	sll	a5,a5,0x3
    80005040:	94be                	add	s1,s1,a5
    80005042:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005046:	fd043503          	ld	a0,-48(s0)
    8000504a:	db5fe0ef          	jal	80003dfe <fileclose>
    fileclose(wf);
    8000504e:	fc843503          	ld	a0,-56(s0)
    80005052:	dadfe0ef          	jal	80003dfe <fileclose>
    return -1;
    80005056:	57fd                	li	a5,-1
    80005058:	a01d                	j	8000507e <sys_pipe+0xd0>
    if(fd0 >= 0)
    8000505a:	fc442783          	lw	a5,-60(s0)
    8000505e:	0007c763          	bltz	a5,8000506c <sys_pipe+0xbe>
      p->ofile[fd0] = 0;
    80005062:	07e9                	add	a5,a5,26
    80005064:	078e                	sll	a5,a5,0x3
    80005066:	97a6                	add	a5,a5,s1
    80005068:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    8000506c:	fd043503          	ld	a0,-48(s0)
    80005070:	d8ffe0ef          	jal	80003dfe <fileclose>
    fileclose(wf);
    80005074:	fc843503          	ld	a0,-56(s0)
    80005078:	d87fe0ef          	jal	80003dfe <fileclose>
    return -1;
    8000507c:	57fd                	li	a5,-1
}
    8000507e:	853e                	mv	a0,a5
    80005080:	70e2                	ld	ra,56(sp)
    80005082:	7442                	ld	s0,48(sp)
    80005084:	74a2                	ld	s1,40(sp)
    80005086:	6121                	add	sp,sp,64
    80005088:	8082                	ret
    8000508a:	0000                	unimp
    8000508c:	0000                	unimp
	...

0000000080005090 <kernelvec>:
    80005090:	7111                	add	sp,sp,-256
    80005092:	e006                	sd	ra,0(sp)
    80005094:	e40a                	sd	sp,8(sp)
    80005096:	e80e                	sd	gp,16(sp)
    80005098:	ec12                	sd	tp,24(sp)
    8000509a:	f016                	sd	t0,32(sp)
    8000509c:	f41a                	sd	t1,40(sp)
    8000509e:	f81e                	sd	t2,48(sp)
    800050a0:	e4aa                	sd	a0,72(sp)
    800050a2:	e8ae                	sd	a1,80(sp)
    800050a4:	ecb2                	sd	a2,88(sp)
    800050a6:	f0b6                	sd	a3,96(sp)
    800050a8:	f4ba                	sd	a4,104(sp)
    800050aa:	f8be                	sd	a5,112(sp)
    800050ac:	fcc2                	sd	a6,120(sp)
    800050ae:	e146                	sd	a7,128(sp)
    800050b0:	edf2                	sd	t3,216(sp)
    800050b2:	f1f6                	sd	t4,224(sp)
    800050b4:	f5fa                	sd	t5,232(sp)
    800050b6:	f9fe                	sd	t6,240(sp)
    800050b8:	cacfd0ef          	jal	80002564 <kerneltrap>
    800050bc:	6082                	ld	ra,0(sp)
    800050be:	6122                	ld	sp,8(sp)
    800050c0:	61c2                	ld	gp,16(sp)
    800050c2:	7282                	ld	t0,32(sp)
    800050c4:	7322                	ld	t1,40(sp)
    800050c6:	73c2                	ld	t2,48(sp)
    800050c8:	6526                	ld	a0,72(sp)
    800050ca:	65c6                	ld	a1,80(sp)
    800050cc:	6666                	ld	a2,88(sp)
    800050ce:	7686                	ld	a3,96(sp)
    800050d0:	7726                	ld	a4,104(sp)
    800050d2:	77c6                	ld	a5,112(sp)
    800050d4:	7866                	ld	a6,120(sp)
    800050d6:	688a                	ld	a7,128(sp)
    800050d8:	6e6e                	ld	t3,216(sp)
    800050da:	7e8e                	ld	t4,224(sp)
    800050dc:	7f2e                	ld	t5,232(sp)
    800050de:	7fce                	ld	t6,240(sp)
    800050e0:	6111                	add	sp,sp,256
    800050e2:	10200073          	sret
	...

00000000800050ee <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800050ee:	1141                	add	sp,sp,-16
    800050f0:	e422                	sd	s0,8(sp)
    800050f2:	0800                	add	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800050f4:	0c0007b7          	lui	a5,0xc000
    800050f8:	4705                	li	a4,1
    800050fa:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800050fc:	c3d8                	sw	a4,4(a5)
}
    800050fe:	6422                	ld	s0,8(sp)
    80005100:	0141                	add	sp,sp,16
    80005102:	8082                	ret

0000000080005104 <plicinithart>:

void
plicinithart(void)
{
    80005104:	1141                	add	sp,sp,-16
    80005106:	e406                	sd	ra,8(sp)
    80005108:	e022                	sd	s0,0(sp)
    8000510a:	0800                	add	s0,sp,16
  int hart = cpuid();
    8000510c:	ef8fc0ef          	jal	80001804 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005110:	0085171b          	sllw	a4,a0,0x8
    80005114:	0c0027b7          	lui	a5,0xc002
    80005118:	97ba                	add	a5,a5,a4
    8000511a:	40200713          	li	a4,1026
    8000511e:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005122:	00d5151b          	sllw	a0,a0,0xd
    80005126:	0c2017b7          	lui	a5,0xc201
    8000512a:	97aa                	add	a5,a5,a0
    8000512c:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80005130:	60a2                	ld	ra,8(sp)
    80005132:	6402                	ld	s0,0(sp)
    80005134:	0141                	add	sp,sp,16
    80005136:	8082                	ret

0000000080005138 <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005138:	1141                	add	sp,sp,-16
    8000513a:	e406                	sd	ra,8(sp)
    8000513c:	e022                	sd	s0,0(sp)
    8000513e:	0800                	add	s0,sp,16
  int hart = cpuid();
    80005140:	ec4fc0ef          	jal	80001804 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005144:	00d5151b          	sllw	a0,a0,0xd
    80005148:	0c2017b7          	lui	a5,0xc201
    8000514c:	97aa                	add	a5,a5,a0
  return irq;
}
    8000514e:	43c8                	lw	a0,4(a5)
    80005150:	60a2                	ld	ra,8(sp)
    80005152:	6402                	ld	s0,0(sp)
    80005154:	0141                	add	sp,sp,16
    80005156:	8082                	ret

0000000080005158 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005158:	1101                	add	sp,sp,-32
    8000515a:	ec06                	sd	ra,24(sp)
    8000515c:	e822                	sd	s0,16(sp)
    8000515e:	e426                	sd	s1,8(sp)
    80005160:	1000                	add	s0,sp,32
    80005162:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005164:	ea0fc0ef          	jal	80001804 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80005168:	00d5151b          	sllw	a0,a0,0xd
    8000516c:	0c2017b7          	lui	a5,0xc201
    80005170:	97aa                	add	a5,a5,a0
    80005172:	c3c4                	sw	s1,4(a5)
}
    80005174:	60e2                	ld	ra,24(sp)
    80005176:	6442                	ld	s0,16(sp)
    80005178:	64a2                	ld	s1,8(sp)
    8000517a:	6105                	add	sp,sp,32
    8000517c:	8082                	ret

000000008000517e <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    8000517e:	1141                	add	sp,sp,-16
    80005180:	e406                	sd	ra,8(sp)
    80005182:	e022                	sd	s0,0(sp)
    80005184:	0800                	add	s0,sp,16
  if(i >= NUM)
    80005186:	479d                	li	a5,7
    80005188:	04a7ca63          	blt	a5,a0,800051dc <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    8000518c:	0001c797          	auipc	a5,0x1c
    80005190:	9b478793          	add	a5,a5,-1612 # 80020b40 <disk>
    80005194:	97aa                	add	a5,a5,a0
    80005196:	0187c783          	lbu	a5,24(a5)
    8000519a:	e7b9                	bnez	a5,800051e8 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    8000519c:	00451693          	sll	a3,a0,0x4
    800051a0:	0001c797          	auipc	a5,0x1c
    800051a4:	9a078793          	add	a5,a5,-1632 # 80020b40 <disk>
    800051a8:	6398                	ld	a4,0(a5)
    800051aa:	9736                	add	a4,a4,a3
    800051ac:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    800051b0:	6398                	ld	a4,0(a5)
    800051b2:	9736                	add	a4,a4,a3
    800051b4:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    800051b8:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    800051bc:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    800051c0:	97aa                	add	a5,a5,a0
    800051c2:	4705                	li	a4,1
    800051c4:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    800051c8:	0001c517          	auipc	a0,0x1c
    800051cc:	99050513          	add	a0,a0,-1648 # 80020b58 <disk+0x18>
    800051d0:	c79fc0ef          	jal	80001e48 <wakeup>
}
    800051d4:	60a2                	ld	ra,8(sp)
    800051d6:	6402                	ld	s0,0(sp)
    800051d8:	0141                	add	sp,sp,16
    800051da:	8082                	ret
    panic("free_desc 1");
    800051dc:	00002517          	auipc	a0,0x2
    800051e0:	5dc50513          	add	a0,a0,1500 # 800077b8 <syscalls+0x328>
    800051e4:	d7afb0ef          	jal	8000075e <panic>
    panic("free_desc 2");
    800051e8:	00002517          	auipc	a0,0x2
    800051ec:	5e050513          	add	a0,a0,1504 # 800077c8 <syscalls+0x338>
    800051f0:	d6efb0ef          	jal	8000075e <panic>

00000000800051f4 <virtio_disk_init>:
{
    800051f4:	1101                	add	sp,sp,-32
    800051f6:	ec06                	sd	ra,24(sp)
    800051f8:	e822                	sd	s0,16(sp)
    800051fa:	e426                	sd	s1,8(sp)
    800051fc:	e04a                	sd	s2,0(sp)
    800051fe:	1000                	add	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005200:	00002597          	auipc	a1,0x2
    80005204:	5d858593          	add	a1,a1,1496 # 800077d8 <syscalls+0x348>
    80005208:	0001c517          	auipc	a0,0x1c
    8000520c:	a6050513          	add	a0,a0,-1440 # 80020c68 <disk+0x128>
    80005210:	911fb0ef          	jal	80000b20 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005214:	100017b7          	lui	a5,0x10001
    80005218:	4398                	lw	a4,0(a5)
    8000521a:	2701                	sext.w	a4,a4
    8000521c:	747277b7          	lui	a5,0x74727
    80005220:	97678793          	add	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005224:	12f71f63          	bne	a4,a5,80005362 <virtio_disk_init+0x16e>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005228:	100017b7          	lui	a5,0x10001
    8000522c:	43dc                	lw	a5,4(a5)
    8000522e:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005230:	4709                	li	a4,2
    80005232:	12e79863          	bne	a5,a4,80005362 <virtio_disk_init+0x16e>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005236:	100017b7          	lui	a5,0x10001
    8000523a:	479c                	lw	a5,8(a5)
    8000523c:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    8000523e:	12e79263          	bne	a5,a4,80005362 <virtio_disk_init+0x16e>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80005242:	100017b7          	lui	a5,0x10001
    80005246:	47d8                	lw	a4,12(a5)
    80005248:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000524a:	554d47b7          	lui	a5,0x554d4
    8000524e:	55178793          	add	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005252:	10f71863          	bne	a4,a5,80005362 <virtio_disk_init+0x16e>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005256:	100017b7          	lui	a5,0x10001
    8000525a:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000525e:	4705                	li	a4,1
    80005260:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005262:	470d                	li	a4,3
    80005264:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005266:	4b98                	lw	a4,16(a5)
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005268:	c7ffe6b7          	lui	a3,0xc7ffe
    8000526c:	75f68693          	add	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff47fddadf>
    80005270:	8f75                	and	a4,a4,a3
    80005272:	d398                	sw	a4,32(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005274:	472d                	li	a4,11
    80005276:	dbb8                	sw	a4,112(a5)
  status = *R(VIRTIO_MMIO_STATUS);
    80005278:	5bbc                	lw	a5,112(a5)
    8000527a:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    8000527e:	8ba1                	and	a5,a5,8
    80005280:	0e078763          	beqz	a5,8000536e <virtio_disk_init+0x17a>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005284:	100017b7          	lui	a5,0x10001
    80005288:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    8000528c:	43fc                	lw	a5,68(a5)
    8000528e:	2781                	sext.w	a5,a5
    80005290:	0e079563          	bnez	a5,8000537a <virtio_disk_init+0x186>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005294:	100017b7          	lui	a5,0x10001
    80005298:	5bdc                	lw	a5,52(a5)
    8000529a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000529c:	0e078563          	beqz	a5,80005386 <virtio_disk_init+0x192>
  if(max < NUM)
    800052a0:	471d                	li	a4,7
    800052a2:	0ef77863          	bgeu	a4,a5,80005392 <virtio_disk_init+0x19e>
  disk.desc = kalloc();
    800052a6:	82bfb0ef          	jal	80000ad0 <kalloc>
    800052aa:	0001c497          	auipc	s1,0x1c
    800052ae:	89648493          	add	s1,s1,-1898 # 80020b40 <disk>
    800052b2:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    800052b4:	81dfb0ef          	jal	80000ad0 <kalloc>
    800052b8:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    800052ba:	817fb0ef          	jal	80000ad0 <kalloc>
    800052be:	87aa                	mv	a5,a0
    800052c0:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    800052c2:	6088                	ld	a0,0(s1)
    800052c4:	cd69                	beqz	a0,8000539e <virtio_disk_init+0x1aa>
    800052c6:	0001c717          	auipc	a4,0x1c
    800052ca:	88273703          	ld	a4,-1918(a4) # 80020b48 <disk+0x8>
    800052ce:	cb61                	beqz	a4,8000539e <virtio_disk_init+0x1aa>
    800052d0:	c7f9                	beqz	a5,8000539e <virtio_disk_init+0x1aa>
  memset(disk.desc, 0, PGSIZE);
    800052d2:	6605                	lui	a2,0x1
    800052d4:	4581                	li	a1,0
    800052d6:	99ffb0ef          	jal	80000c74 <memset>
  memset(disk.avail, 0, PGSIZE);
    800052da:	0001c497          	auipc	s1,0x1c
    800052de:	86648493          	add	s1,s1,-1946 # 80020b40 <disk>
    800052e2:	6605                	lui	a2,0x1
    800052e4:	4581                	li	a1,0
    800052e6:	6488                	ld	a0,8(s1)
    800052e8:	98dfb0ef          	jal	80000c74 <memset>
  memset(disk.used, 0, PGSIZE);
    800052ec:	6605                	lui	a2,0x1
    800052ee:	4581                	li	a1,0
    800052f0:	6888                	ld	a0,16(s1)
    800052f2:	983fb0ef          	jal	80000c74 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800052f6:	100017b7          	lui	a5,0x10001
    800052fa:	4721                	li	a4,8
    800052fc:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800052fe:	4098                	lw	a4,0(s1)
    80005300:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005304:	40d8                	lw	a4,4(s1)
    80005306:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    8000530a:	6498                	ld	a4,8(s1)
    8000530c:	0007069b          	sext.w	a3,a4
    80005310:	08d7a823          	sw	a3,144(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005314:	9701                	sra	a4,a4,0x20
    80005316:	08e7aa23          	sw	a4,148(a5)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    8000531a:	6898                	ld	a4,16(s1)
    8000531c:	0007069b          	sext.w	a3,a4
    80005320:	0ad7a023          	sw	a3,160(a5)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005324:	9701                	sra	a4,a4,0x20
    80005326:	0ae7a223          	sw	a4,164(a5)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    8000532a:	4705                	li	a4,1
    8000532c:	c3f8                	sw	a4,68(a5)
    disk.free[i] = 1;
    8000532e:	00e48c23          	sb	a4,24(s1)
    80005332:	00e48ca3          	sb	a4,25(s1)
    80005336:	00e48d23          	sb	a4,26(s1)
    8000533a:	00e48da3          	sb	a4,27(s1)
    8000533e:	00e48e23          	sb	a4,28(s1)
    80005342:	00e48ea3          	sb	a4,29(s1)
    80005346:	00e48f23          	sb	a4,30(s1)
    8000534a:	00e48fa3          	sb	a4,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    8000534e:	00496913          	or	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005352:	0727a823          	sw	s2,112(a5)
}
    80005356:	60e2                	ld	ra,24(sp)
    80005358:	6442                	ld	s0,16(sp)
    8000535a:	64a2                	ld	s1,8(sp)
    8000535c:	6902                	ld	s2,0(sp)
    8000535e:	6105                	add	sp,sp,32
    80005360:	8082                	ret
    panic("could not find virtio disk");
    80005362:	00002517          	auipc	a0,0x2
    80005366:	48650513          	add	a0,a0,1158 # 800077e8 <syscalls+0x358>
    8000536a:	bf4fb0ef          	jal	8000075e <panic>
    panic("virtio disk FEATURES_OK unset");
    8000536e:	00002517          	auipc	a0,0x2
    80005372:	49a50513          	add	a0,a0,1178 # 80007808 <syscalls+0x378>
    80005376:	be8fb0ef          	jal	8000075e <panic>
    panic("virtio disk should not be ready");
    8000537a:	00002517          	auipc	a0,0x2
    8000537e:	4ae50513          	add	a0,a0,1198 # 80007828 <syscalls+0x398>
    80005382:	bdcfb0ef          	jal	8000075e <panic>
    panic("virtio disk has no queue 0");
    80005386:	00002517          	auipc	a0,0x2
    8000538a:	4c250513          	add	a0,a0,1218 # 80007848 <syscalls+0x3b8>
    8000538e:	bd0fb0ef          	jal	8000075e <panic>
    panic("virtio disk max queue too short");
    80005392:	00002517          	auipc	a0,0x2
    80005396:	4d650513          	add	a0,a0,1238 # 80007868 <syscalls+0x3d8>
    8000539a:	bc4fb0ef          	jal	8000075e <panic>
    panic("virtio disk kalloc");
    8000539e:	00002517          	auipc	a0,0x2
    800053a2:	4ea50513          	add	a0,a0,1258 # 80007888 <syscalls+0x3f8>
    800053a6:	bb8fb0ef          	jal	8000075e <panic>

00000000800053aa <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800053aa:	7159                	add	sp,sp,-112
    800053ac:	f486                	sd	ra,104(sp)
    800053ae:	f0a2                	sd	s0,96(sp)
    800053b0:	eca6                	sd	s1,88(sp)
    800053b2:	e8ca                	sd	s2,80(sp)
    800053b4:	e4ce                	sd	s3,72(sp)
    800053b6:	e0d2                	sd	s4,64(sp)
    800053b8:	fc56                	sd	s5,56(sp)
    800053ba:	f85a                	sd	s6,48(sp)
    800053bc:	f45e                	sd	s7,40(sp)
    800053be:	f062                	sd	s8,32(sp)
    800053c0:	ec66                	sd	s9,24(sp)
    800053c2:	e86a                	sd	s10,16(sp)
    800053c4:	1880                	add	s0,sp,112
    800053c6:	8a2a                	mv	s4,a0
    800053c8:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800053ca:	00c52c83          	lw	s9,12(a0)
    800053ce:	001c9c9b          	sllw	s9,s9,0x1
    800053d2:	1c82                	sll	s9,s9,0x20
    800053d4:	020cdc93          	srl	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    800053d8:	0001c517          	auipc	a0,0x1c
    800053dc:	89050513          	add	a0,a0,-1904 # 80020c68 <disk+0x128>
    800053e0:	fc0fb0ef          	jal	80000ba0 <acquire>
  for(int i = 0; i < 3; i++){
    800053e4:	4901                	li	s2,0
  for(int i = 0; i < NUM; i++){
    800053e6:	44a1                	li	s1,8
      disk.free[i] = 0;
    800053e8:	0001bb17          	auipc	s6,0x1b
    800053ec:	758b0b13          	add	s6,s6,1880 # 80020b40 <disk>
  for(int i = 0; i < 3; i++){
    800053f0:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    800053f2:	0001cc17          	auipc	s8,0x1c
    800053f6:	876c0c13          	add	s8,s8,-1930 # 80020c68 <disk+0x128>
    800053fa:	a8b1                	j	80005456 <virtio_disk_rw+0xac>
      disk.free[i] = 0;
    800053fc:	00fb0733          	add	a4,s6,a5
    80005400:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80005404:	c11c                	sw	a5,0(a0)
    if(idx[i] < 0){
    80005406:	0207c563          	bltz	a5,80005430 <virtio_disk_rw+0x86>
  for(int i = 0; i < 3; i++){
    8000540a:	2605                	addw	a2,a2,1 # 1001 <_entry-0x7fffefff>
    8000540c:	0591                	add	a1,a1,4
    8000540e:	05560963          	beq	a2,s5,80005460 <virtio_disk_rw+0xb6>
    idx[i] = alloc_desc();
    80005412:	852e                	mv	a0,a1
  for(int i = 0; i < NUM; i++){
    80005414:	0001b717          	auipc	a4,0x1b
    80005418:	72c70713          	add	a4,a4,1836 # 80020b40 <disk>
    8000541c:	87ca                	mv	a5,s2
    if(disk.free[i]){
    8000541e:	01874683          	lbu	a3,24(a4)
    80005422:	fee9                	bnez	a3,800053fc <virtio_disk_rw+0x52>
  for(int i = 0; i < NUM; i++){
    80005424:	2785                	addw	a5,a5,1
    80005426:	0705                	add	a4,a4,1
    80005428:	fe979be3          	bne	a5,s1,8000541e <virtio_disk_rw+0x74>
    idx[i] = alloc_desc();
    8000542c:	57fd                	li	a5,-1
    8000542e:	c11c                	sw	a5,0(a0)
      for(int j = 0; j < i; j++)
    80005430:	00c05c63          	blez	a2,80005448 <virtio_disk_rw+0x9e>
    80005434:	060a                	sll	a2,a2,0x2
    80005436:	01360d33          	add	s10,a2,s3
        free_desc(idx[j]);
    8000543a:	0009a503          	lw	a0,0(s3)
    8000543e:	d41ff0ef          	jal	8000517e <free_desc>
      for(int j = 0; j < i; j++)
    80005442:	0991                	add	s3,s3,4
    80005444:	ffa99be3          	bne	s3,s10,8000543a <virtio_disk_rw+0x90>
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005448:	85e2                	mv	a1,s8
    8000544a:	0001b517          	auipc	a0,0x1b
    8000544e:	70e50513          	add	a0,a0,1806 # 80020b58 <disk+0x18>
    80005452:	9abfc0ef          	jal	80001dfc <sleep>
  for(int i = 0; i < 3; i++){
    80005456:	f9040993          	add	s3,s0,-112
{
    8000545a:	85ce                	mv	a1,s3
  for(int i = 0; i < 3; i++){
    8000545c:	864a                	mv	a2,s2
    8000545e:	bf55                	j	80005412 <virtio_disk_rw+0x68>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005460:	f9042503          	lw	a0,-112(s0)
    80005464:	00a50713          	add	a4,a0,10
    80005468:	0712                	sll	a4,a4,0x4

  if(write)
    8000546a:	0001b797          	auipc	a5,0x1b
    8000546e:	6d678793          	add	a5,a5,1750 # 80020b40 <disk>
    80005472:	00e786b3          	add	a3,a5,a4
    80005476:	01703633          	snez	a2,s7
    8000547a:	c690                	sw	a2,8(a3)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    8000547c:	0006a623          	sw	zero,12(a3)
  buf0->sector = sector;
    80005480:	0196b823          	sd	s9,16(a3)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80005484:	f6070613          	add	a2,a4,-160
    80005488:	6394                	ld	a3,0(a5)
    8000548a:	96b2                	add	a3,a3,a2
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000548c:	00870593          	add	a1,a4,8
    80005490:	95be                	add	a1,a1,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005492:	e28c                	sd	a1,0(a3)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005494:	0007b803          	ld	a6,0(a5)
    80005498:	9642                	add	a2,a2,a6
    8000549a:	46c1                	li	a3,16
    8000549c:	c614                	sw	a3,8(a2)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    8000549e:	4585                	li	a1,1
    800054a0:	00b61623          	sh	a1,12(a2)
  disk.desc[idx[0]].next = idx[1];
    800054a4:	f9442683          	lw	a3,-108(s0)
    800054a8:	00d61723          	sh	a3,14(a2)

  disk.desc[idx[1]].addr = (uint64) b->data;
    800054ac:	0692                	sll	a3,a3,0x4
    800054ae:	9836                	add	a6,a6,a3
    800054b0:	058a0613          	add	a2,s4,88
    800054b4:	00c83023          	sd	a2,0(a6)
  disk.desc[idx[1]].len = BSIZE;
    800054b8:	0007b803          	ld	a6,0(a5)
    800054bc:	96c2                	add	a3,a3,a6
    800054be:	40000613          	li	a2,1024
    800054c2:	c690                	sw	a2,8(a3)
  if(write)
    800054c4:	001bb613          	seqz	a2,s7
    800054c8:	0016161b          	sllw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800054cc:	00166613          	or	a2,a2,1
    800054d0:	00c69623          	sh	a2,12(a3)
  disk.desc[idx[1]].next = idx[2];
    800054d4:	f9842603          	lw	a2,-104(s0)
    800054d8:	00c69723          	sh	a2,14(a3)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    800054dc:	00250693          	add	a3,a0,2
    800054e0:	0692                	sll	a3,a3,0x4
    800054e2:	96be                	add	a3,a3,a5
    800054e4:	58fd                	li	a7,-1
    800054e6:	01168823          	sb	a7,16(a3)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    800054ea:	0612                	sll	a2,a2,0x4
    800054ec:	9832                	add	a6,a6,a2
    800054ee:	f9070713          	add	a4,a4,-112
    800054f2:	973e                	add	a4,a4,a5
    800054f4:	00e83023          	sd	a4,0(a6)
  disk.desc[idx[2]].len = 1;
    800054f8:	6398                	ld	a4,0(a5)
    800054fa:	9732                	add	a4,a4,a2
    800054fc:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    800054fe:	4609                	li	a2,2
    80005500:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[2]].next = 0;
    80005504:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005508:	00ba2223          	sw	a1,4(s4)
  disk.info[idx[0]].b = b;
    8000550c:	0146b423          	sd	s4,8(a3)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005510:	6794                	ld	a3,8(a5)
    80005512:	0026d703          	lhu	a4,2(a3)
    80005516:	8b1d                	and	a4,a4,7
    80005518:	0706                	sll	a4,a4,0x1
    8000551a:	96ba                	add	a3,a3,a4
    8000551c:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005520:	0ff0000f          	fence

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005524:	6798                	ld	a4,8(a5)
    80005526:	00275783          	lhu	a5,2(a4)
    8000552a:	2785                	addw	a5,a5,1
    8000552c:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005530:	0ff0000f          	fence

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005534:	100017b7          	lui	a5,0x10001
    80005538:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    8000553c:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    80005540:	0001b917          	auipc	s2,0x1b
    80005544:	72890913          	add	s2,s2,1832 # 80020c68 <disk+0x128>
  while(b->disk == 1) {
    80005548:	4485                	li	s1,1
    8000554a:	00b79a63          	bne	a5,a1,8000555e <virtio_disk_rw+0x1b4>
    sleep(b, &disk.vdisk_lock);
    8000554e:	85ca                	mv	a1,s2
    80005550:	8552                	mv	a0,s4
    80005552:	8abfc0ef          	jal	80001dfc <sleep>
  while(b->disk == 1) {
    80005556:	004a2783          	lw	a5,4(s4)
    8000555a:	fe978ae3          	beq	a5,s1,8000554e <virtio_disk_rw+0x1a4>
  }

  disk.info[idx[0]].b = 0;
    8000555e:	f9042903          	lw	s2,-112(s0)
    80005562:	00290713          	add	a4,s2,2
    80005566:	0712                	sll	a4,a4,0x4
    80005568:	0001b797          	auipc	a5,0x1b
    8000556c:	5d878793          	add	a5,a5,1496 # 80020b40 <disk>
    80005570:	97ba                	add	a5,a5,a4
    80005572:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005576:	0001b997          	auipc	s3,0x1b
    8000557a:	5ca98993          	add	s3,s3,1482 # 80020b40 <disk>
    8000557e:	00491713          	sll	a4,s2,0x4
    80005582:	0009b783          	ld	a5,0(s3)
    80005586:	97ba                	add	a5,a5,a4
    80005588:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    8000558c:	854a                	mv	a0,s2
    8000558e:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005592:	bedff0ef          	jal	8000517e <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005596:	8885                	and	s1,s1,1
    80005598:	f0fd                	bnez	s1,8000557e <virtio_disk_rw+0x1d4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    8000559a:	0001b517          	auipc	a0,0x1b
    8000559e:	6ce50513          	add	a0,a0,1742 # 80020c68 <disk+0x128>
    800055a2:	e96fb0ef          	jal	80000c38 <release>
}
    800055a6:	70a6                	ld	ra,104(sp)
    800055a8:	7406                	ld	s0,96(sp)
    800055aa:	64e6                	ld	s1,88(sp)
    800055ac:	6946                	ld	s2,80(sp)
    800055ae:	69a6                	ld	s3,72(sp)
    800055b0:	6a06                	ld	s4,64(sp)
    800055b2:	7ae2                	ld	s5,56(sp)
    800055b4:	7b42                	ld	s6,48(sp)
    800055b6:	7ba2                	ld	s7,40(sp)
    800055b8:	7c02                	ld	s8,32(sp)
    800055ba:	6ce2                	ld	s9,24(sp)
    800055bc:	6d42                	ld	s10,16(sp)
    800055be:	6165                	add	sp,sp,112
    800055c0:	8082                	ret

00000000800055c2 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    800055c2:	1101                	add	sp,sp,-32
    800055c4:	ec06                	sd	ra,24(sp)
    800055c6:	e822                	sd	s0,16(sp)
    800055c8:	e426                	sd	s1,8(sp)
    800055ca:	1000                	add	s0,sp,32
  acquire(&disk.vdisk_lock);
    800055cc:	0001b497          	auipc	s1,0x1b
    800055d0:	57448493          	add	s1,s1,1396 # 80020b40 <disk>
    800055d4:	0001b517          	auipc	a0,0x1b
    800055d8:	69450513          	add	a0,a0,1684 # 80020c68 <disk+0x128>
    800055dc:	dc4fb0ef          	jal	80000ba0 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    800055e0:	10001737          	lui	a4,0x10001
    800055e4:	533c                	lw	a5,96(a4)
    800055e6:	8b8d                	and	a5,a5,3
    800055e8:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    800055ea:	0ff0000f          	fence

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    800055ee:	689c                	ld	a5,16(s1)
    800055f0:	0204d703          	lhu	a4,32(s1)
    800055f4:	0027d783          	lhu	a5,2(a5)
    800055f8:	04f70663          	beq	a4,a5,80005644 <virtio_disk_intr+0x82>
    __sync_synchronize();
    800055fc:	0ff0000f          	fence
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005600:	6898                	ld	a4,16(s1)
    80005602:	0204d783          	lhu	a5,32(s1)
    80005606:	8b9d                	and	a5,a5,7
    80005608:	078e                	sll	a5,a5,0x3
    8000560a:	97ba                	add	a5,a5,a4
    8000560c:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    8000560e:	00278713          	add	a4,a5,2
    80005612:	0712                	sll	a4,a4,0x4
    80005614:	9726                	add	a4,a4,s1
    80005616:	01074703          	lbu	a4,16(a4) # 10001010 <_entry-0x6fffeff0>
    8000561a:	e321                	bnez	a4,8000565a <virtio_disk_intr+0x98>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    8000561c:	0789                	add	a5,a5,2
    8000561e:	0792                	sll	a5,a5,0x4
    80005620:	97a6                	add	a5,a5,s1
    80005622:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005624:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005628:	821fc0ef          	jal	80001e48 <wakeup>

    disk.used_idx += 1;
    8000562c:	0204d783          	lhu	a5,32(s1)
    80005630:	2785                	addw	a5,a5,1
    80005632:	17c2                	sll	a5,a5,0x30
    80005634:	93c1                	srl	a5,a5,0x30
    80005636:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    8000563a:	6898                	ld	a4,16(s1)
    8000563c:	00275703          	lhu	a4,2(a4)
    80005640:	faf71ee3          	bne	a4,a5,800055fc <virtio_disk_intr+0x3a>
  }

  release(&disk.vdisk_lock);
    80005644:	0001b517          	auipc	a0,0x1b
    80005648:	62450513          	add	a0,a0,1572 # 80020c68 <disk+0x128>
    8000564c:	decfb0ef          	jal	80000c38 <release>
}
    80005650:	60e2                	ld	ra,24(sp)
    80005652:	6442                	ld	s0,16(sp)
    80005654:	64a2                	ld	s1,8(sp)
    80005656:	6105                	add	sp,sp,32
    80005658:	8082                	ret
      panic("virtio_disk_intr status");
    8000565a:	00002517          	auipc	a0,0x2
    8000565e:	24650513          	add	a0,a0,582 # 800078a0 <syscalls+0x410>
    80005662:	8fcfb0ef          	jal	8000075e <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	sll	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	8282                	jr	t0

000000008000609c <userret>:
    8000609c:	12000073          	sfence.vma
    800060a0:	18051073          	csrw	satp,a0
    800060a4:	12000073          	sfence.vma
    800060a8:	02000537          	lui	a0,0x2000
    800060ac:	357d                	addw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060ae:	0536                	sll	a0,a0,0xd
    800060b0:	02853083          	ld	ra,40(a0)
    800060b4:	03053103          	ld	sp,48(a0)
    800060b8:	03853183          	ld	gp,56(a0)
    800060bc:	04053203          	ld	tp,64(a0)
    800060c0:	04853283          	ld	t0,72(a0)
    800060c4:	05053303          	ld	t1,80(a0)
    800060c8:	05853383          	ld	t2,88(a0)
    800060cc:	7120                	ld	s0,96(a0)
    800060ce:	7524                	ld	s1,104(a0)
    800060d0:	7d2c                	ld	a1,120(a0)
    800060d2:	6150                	ld	a2,128(a0)
    800060d4:	6554                	ld	a3,136(a0)
    800060d6:	6958                	ld	a4,144(a0)
    800060d8:	6d5c                	ld	a5,152(a0)
    800060da:	0a053803          	ld	a6,160(a0)
    800060de:	0a853883          	ld	a7,168(a0)
    800060e2:	0b053903          	ld	s2,176(a0)
    800060e6:	0b853983          	ld	s3,184(a0)
    800060ea:	0c053a03          	ld	s4,192(a0)
    800060ee:	0c853a83          	ld	s5,200(a0)
    800060f2:	0d053b03          	ld	s6,208(a0)
    800060f6:	0d853b83          	ld	s7,216(a0)
    800060fa:	0e053c03          	ld	s8,224(a0)
    800060fe:	0e853c83          	ld	s9,232(a0)
    80006102:	0f053d03          	ld	s10,240(a0)
    80006106:	0f853d83          	ld	s11,248(a0)
    8000610a:	10053e03          	ld	t3,256(a0)
    8000610e:	10853e83          	ld	t4,264(a0)
    80006112:	11053f03          	ld	t5,272(a0)
    80006116:	11853f83          	ld	t6,280(a0)
    8000611a:	7928                	ld	a0,112(a0)
    8000611c:	10200073          	sret
	...
