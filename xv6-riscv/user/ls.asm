
user/_ls:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <fmtname>:
#include "kernel/fs.h"
#include "kernel/fcntl.h"

char*
fmtname(char *path)
{
   0:	7179                	add	sp,sp,-48
   2:	f406                	sd	ra,40(sp)
   4:	f022                	sd	s0,32(sp)
   6:	ec26                	sd	s1,24(sp)
   8:	e84a                	sd	s2,16(sp)
   a:	e44e                	sd	s3,8(sp)
   c:	1800                	add	s0,sp,48
   e:	84aa                	mv	s1,a0
  static char buf[DIRSIZ+1];
  char *p;

  // Find first character after last slash.
  for(p=path+strlen(path); p >= path && *p != '/'; p--)
  10:	2a8000ef          	jal	2b8 <strlen>
  14:	02051793          	sll	a5,a0,0x20
  18:	9381                	srl	a5,a5,0x20
  1a:	97a6                	add	a5,a5,s1
  1c:	02f00693          	li	a3,47
  20:	0097e963          	bltu	a5,s1,32 <fmtname+0x32>
  24:	0007c703          	lbu	a4,0(a5)
  28:	00d70563          	beq	a4,a3,32 <fmtname+0x32>
  2c:	17fd                	add	a5,a5,-1
  2e:	fe97fbe3          	bgeu	a5,s1,24 <fmtname+0x24>
    ;
  p++;
  32:	00178493          	add	s1,a5,1

  // Return blank-padded name.
  if(strlen(p) >= DIRSIZ)
  36:	8526                	mv	a0,s1
  38:	280000ef          	jal	2b8 <strlen>
  3c:	2501                	sext.w	a0,a0
  3e:	47b5                	li	a5,13
  40:	00a7fa63          	bgeu	a5,a0,54 <fmtname+0x54>
    return p;
  memmove(buf, p, strlen(p));
  memset(buf+strlen(p), ' ', DIRSIZ-strlen(p));
  return buf;
}
  44:	8526                	mv	a0,s1
  46:	70a2                	ld	ra,40(sp)
  48:	7402                	ld	s0,32(sp)
  4a:	64e2                	ld	s1,24(sp)
  4c:	6942                	ld	s2,16(sp)
  4e:	69a2                	ld	s3,8(sp)
  50:	6145                	add	sp,sp,48
  52:	8082                	ret
  memmove(buf, p, strlen(p));
  54:	8526                	mv	a0,s1
  56:	262000ef          	jal	2b8 <strlen>
  5a:	00001997          	auipc	s3,0x1
  5e:	fb698993          	add	s3,s3,-74 # 1010 <buf.0>
  62:	0005061b          	sext.w	a2,a0
  66:	85a6                	mv	a1,s1
  68:	854e                	mv	a0,s3
  6a:	460000ef          	jal	4ca <memmove>
  memset(buf+strlen(p), ' ', DIRSIZ-strlen(p));
  6e:	8526                	mv	a0,s1
  70:	248000ef          	jal	2b8 <strlen>
  74:	0005091b          	sext.w	s2,a0
  78:	8526                	mv	a0,s1
  7a:	23e000ef          	jal	2b8 <strlen>
  7e:	1902                	sll	s2,s2,0x20
  80:	02095913          	srl	s2,s2,0x20
  84:	4639                	li	a2,14
  86:	9e09                	subw	a2,a2,a0
  88:	02000593          	li	a1,32
  8c:	01298533          	add	a0,s3,s2
  90:	252000ef          	jal	2e2 <memset>
  return buf;
  94:	84ce                	mv	s1,s3
  96:	b77d                	j	44 <fmtname+0x44>

0000000000000098 <ls>:

void
ls(char *path)
{
  98:	d9010113          	add	sp,sp,-624
  9c:	26113423          	sd	ra,616(sp)
  a0:	26813023          	sd	s0,608(sp)
  a4:	24913c23          	sd	s1,600(sp)
  a8:	25213823          	sd	s2,592(sp)
  ac:	25313423          	sd	s3,584(sp)
  b0:	25413023          	sd	s4,576(sp)
  b4:	23513c23          	sd	s5,568(sp)
  b8:	1c80                	add	s0,sp,624
  ba:	892a                	mv	s2,a0
  char buf[512], *p;
  int fd;
  struct dirent de;
  struct stat st;

  if((fd = open(path, O_RDONLY)) < 0){
  bc:	4581                	li	a1,0
  be:	4fa000ef          	jal	5b8 <open>
  c2:	06054763          	bltz	a0,130 <ls+0x98>
  c6:	84aa                	mv	s1,a0
    fprintf(2, "ls: cannot open %s\n", path);
    return;
  }

  if(fstat(fd, &st) < 0){
  c8:	d9840593          	add	a1,s0,-616
  cc:	504000ef          	jal	5d0 <fstat>
  d0:	06054963          	bltz	a0,142 <ls+0xaa>
    fprintf(2, "ls: cannot stat %s\n", path);
    close(fd);
    return;
  }

  switch(st.type){
  d4:	da041783          	lh	a5,-608(s0)
  d8:	4705                	li	a4,1
  da:	08e78063          	beq	a5,a4,15a <ls+0xc2>
  de:	37f9                	addw	a5,a5,-2
  e0:	17c2                	sll	a5,a5,0x30
  e2:	93c1                	srl	a5,a5,0x30
  e4:	02f76263          	bltu	a4,a5,108 <ls+0x70>
  case T_DEVICE:
  case T_FILE:
    printf("%s %d %d %d\n", fmtname(path), st.type, st.ino, (int) st.size);
  e8:	854a                	mv	a0,s2
  ea:	f17ff0ef          	jal	0 <fmtname>
  ee:	85aa                	mv	a1,a0
  f0:	da842703          	lw	a4,-600(s0)
  f4:	d9c42683          	lw	a3,-612(s0)
  f8:	da041603          	lh	a2,-608(s0)
  fc:	00001517          	auipc	a0,0x1
 100:	a7450513          	add	a0,a0,-1420 # b70 <malloc+0x112>
 104:	0a7000ef          	jal	9aa <printf>
      }
      printf("%s %d %d %d\n", fmtname(buf), st.type, st.ino, (int) st.size);
    }
    break;
  }
  close(fd);
 108:	8526                	mv	a0,s1
 10a:	496000ef          	jal	5a0 <close>
}
 10e:	26813083          	ld	ra,616(sp)
 112:	26013403          	ld	s0,608(sp)
 116:	25813483          	ld	s1,600(sp)
 11a:	25013903          	ld	s2,592(sp)
 11e:	24813983          	ld	s3,584(sp)
 122:	24013a03          	ld	s4,576(sp)
 126:	23813a83          	ld	s5,568(sp)
 12a:	27010113          	add	sp,sp,624
 12e:	8082                	ret
    fprintf(2, "ls: cannot open %s\n", path);
 130:	864a                	mv	a2,s2
 132:	00001597          	auipc	a1,0x1
 136:	a0e58593          	add	a1,a1,-1522 # b40 <malloc+0xe2>
 13a:	4509                	li	a0,2
 13c:	045000ef          	jal	980 <fprintf>
    return;
 140:	b7f9                	j	10e <ls+0x76>
    fprintf(2, "ls: cannot stat %s\n", path);
 142:	864a                	mv	a2,s2
 144:	00001597          	auipc	a1,0x1
 148:	a1458593          	add	a1,a1,-1516 # b58 <malloc+0xfa>
 14c:	4509                	li	a0,2
 14e:	033000ef          	jal	980 <fprintf>
    close(fd);
 152:	8526                	mv	a0,s1
 154:	44c000ef          	jal	5a0 <close>
    return;
 158:	bf5d                	j	10e <ls+0x76>
    if(strlen(path) + 1 + DIRSIZ + 1 > sizeof buf){
 15a:	854a                	mv	a0,s2
 15c:	15c000ef          	jal	2b8 <strlen>
 160:	2541                	addw	a0,a0,16
 162:	20000793          	li	a5,512
 166:	00a7f963          	bgeu	a5,a0,178 <ls+0xe0>
      printf("ls: path too long\n");
 16a:	00001517          	auipc	a0,0x1
 16e:	a1650513          	add	a0,a0,-1514 # b80 <malloc+0x122>
 172:	039000ef          	jal	9aa <printf>
      break;
 176:	bf49                	j	108 <ls+0x70>
    strcpy(buf, path);
 178:	85ca                	mv	a1,s2
 17a:	dc040513          	add	a0,s0,-576
 17e:	0f2000ef          	jal	270 <strcpy>
    p = buf+strlen(buf);
 182:	dc040513          	add	a0,s0,-576
 186:	132000ef          	jal	2b8 <strlen>
 18a:	1502                	sll	a0,a0,0x20
 18c:	9101                	srl	a0,a0,0x20
 18e:	dc040793          	add	a5,s0,-576
 192:	00a78933          	add	s2,a5,a0
    *p++ = '/';
 196:	00190993          	add	s3,s2,1
 19a:	02f00793          	li	a5,47
 19e:	00f90023          	sb	a5,0(s2)
      printf("%s %d %d %d\n", fmtname(buf), st.type, st.ino, (int) st.size);
 1a2:	00001a17          	auipc	s4,0x1
 1a6:	9cea0a13          	add	s4,s4,-1586 # b70 <malloc+0x112>
        printf("ls: cannot stat %s\n", buf);
 1aa:	00001a97          	auipc	s5,0x1
 1ae:	9aea8a93          	add	s5,s5,-1618 # b58 <malloc+0xfa>
    while(read(fd, &de, sizeof(de)) == sizeof(de)){
 1b2:	a031                	j	1be <ls+0x126>
        printf("ls: cannot stat %s\n", buf);
 1b4:	dc040593          	add	a1,s0,-576
 1b8:	8556                	mv	a0,s5
 1ba:	7f0000ef          	jal	9aa <printf>
    while(read(fd, &de, sizeof(de)) == sizeof(de)){
 1be:	4641                	li	a2,16
 1c0:	db040593          	add	a1,s0,-592
 1c4:	8526                	mv	a0,s1
 1c6:	3ca000ef          	jal	590 <read>
 1ca:	47c1                	li	a5,16
 1cc:	f2f51ee3          	bne	a0,a5,108 <ls+0x70>
      if(de.inum == 0)
 1d0:	db045783          	lhu	a5,-592(s0)
 1d4:	d7ed                	beqz	a5,1be <ls+0x126>
      memmove(p, de.name, DIRSIZ);
 1d6:	4639                	li	a2,14
 1d8:	db240593          	add	a1,s0,-590
 1dc:	854e                	mv	a0,s3
 1de:	2ec000ef          	jal	4ca <memmove>
      p[DIRSIZ] = 0;
 1e2:	000907a3          	sb	zero,15(s2)
      if(stat(buf, &st) < 0){
 1e6:	d9840593          	add	a1,s0,-616
 1ea:	dc040513          	add	a0,s0,-576
 1ee:	1aa000ef          	jal	398 <stat>
 1f2:	fc0541e3          	bltz	a0,1b4 <ls+0x11c>
      printf("%s %d %d %d\n", fmtname(buf), st.type, st.ino, (int) st.size);
 1f6:	dc040513          	add	a0,s0,-576
 1fa:	e07ff0ef          	jal	0 <fmtname>
 1fe:	85aa                	mv	a1,a0
 200:	da842703          	lw	a4,-600(s0)
 204:	d9c42683          	lw	a3,-612(s0)
 208:	da041603          	lh	a2,-608(s0)
 20c:	8552                	mv	a0,s4
 20e:	79c000ef          	jal	9aa <printf>
 212:	b775                	j	1be <ls+0x126>

0000000000000214 <main>:

int
main(int argc, char *argv[])
{
 214:	1101                	add	sp,sp,-32
 216:	ec06                	sd	ra,24(sp)
 218:	e822                	sd	s0,16(sp)
 21a:	e426                	sd	s1,8(sp)
 21c:	e04a                	sd	s2,0(sp)
 21e:	1000                	add	s0,sp,32
  int i;

  if(argc < 2){
 220:	4785                	li	a5,1
 222:	02a7d563          	bge	a5,a0,24c <main+0x38>
 226:	00858493          	add	s1,a1,8
 22a:	ffe5091b          	addw	s2,a0,-2
 22e:	02091793          	sll	a5,s2,0x20
 232:	01d7d913          	srl	s2,a5,0x1d
 236:	05c1                	add	a1,a1,16
 238:	992e                	add	s2,s2,a1
    ls(".");
    exit(0);
  }
  for(i=1; i<argc; i++)
    ls(argv[i]);
 23a:	6088                	ld	a0,0(s1)
 23c:	e5dff0ef          	jal	98 <ls>
  for(i=1; i<argc; i++)
 240:	04a1                	add	s1,s1,8
 242:	ff249ce3          	bne	s1,s2,23a <main+0x26>
  exit(0);
 246:	4501                	li	a0,0
 248:	330000ef          	jal	578 <exit>
    ls(".");
 24c:	00001517          	auipc	a0,0x1
 250:	94c50513          	add	a0,a0,-1716 # b98 <malloc+0x13a>
 254:	e45ff0ef          	jal	98 <ls>
    exit(0);
 258:	4501                	li	a0,0
 25a:	31e000ef          	jal	578 <exit>

000000000000025e <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start()
{
 25e:	1141                	add	sp,sp,-16
 260:	e406                	sd	ra,8(sp)
 262:	e022                	sd	s0,0(sp)
 264:	0800                	add	s0,sp,16
  extern int main();
  main();
 266:	fafff0ef          	jal	214 <main>
  exit(0);
 26a:	4501                	li	a0,0
 26c:	30c000ef          	jal	578 <exit>

0000000000000270 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 270:	1141                	add	sp,sp,-16
 272:	e422                	sd	s0,8(sp)
 274:	0800                	add	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 276:	87aa                	mv	a5,a0
 278:	0585                	add	a1,a1,1
 27a:	0785                	add	a5,a5,1
 27c:	fff5c703          	lbu	a4,-1(a1)
 280:	fee78fa3          	sb	a4,-1(a5)
 284:	fb75                	bnez	a4,278 <strcpy+0x8>
    ;
  return os;
}
 286:	6422                	ld	s0,8(sp)
 288:	0141                	add	sp,sp,16
 28a:	8082                	ret

000000000000028c <strcmp>:

int
strcmp(const char *p, const char *q)
{
 28c:	1141                	add	sp,sp,-16
 28e:	e422                	sd	s0,8(sp)
 290:	0800                	add	s0,sp,16
  while(*p && *p == *q)
 292:	00054783          	lbu	a5,0(a0)
 296:	cb91                	beqz	a5,2aa <strcmp+0x1e>
 298:	0005c703          	lbu	a4,0(a1)
 29c:	00f71763          	bne	a4,a5,2aa <strcmp+0x1e>
    p++, q++;
 2a0:	0505                	add	a0,a0,1
 2a2:	0585                	add	a1,a1,1
  while(*p && *p == *q)
 2a4:	00054783          	lbu	a5,0(a0)
 2a8:	fbe5                	bnez	a5,298 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 2aa:	0005c503          	lbu	a0,0(a1)
}
 2ae:	40a7853b          	subw	a0,a5,a0
 2b2:	6422                	ld	s0,8(sp)
 2b4:	0141                	add	sp,sp,16
 2b6:	8082                	ret

00000000000002b8 <strlen>:

uint
strlen(const char *s)
{
 2b8:	1141                	add	sp,sp,-16
 2ba:	e422                	sd	s0,8(sp)
 2bc:	0800                	add	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 2be:	00054783          	lbu	a5,0(a0)
 2c2:	cf91                	beqz	a5,2de <strlen+0x26>
 2c4:	0505                	add	a0,a0,1
 2c6:	87aa                	mv	a5,a0
 2c8:	86be                	mv	a3,a5
 2ca:	0785                	add	a5,a5,1
 2cc:	fff7c703          	lbu	a4,-1(a5)
 2d0:	ff65                	bnez	a4,2c8 <strlen+0x10>
 2d2:	40a6853b          	subw	a0,a3,a0
 2d6:	2505                	addw	a0,a0,1
    ;
  return n;
}
 2d8:	6422                	ld	s0,8(sp)
 2da:	0141                	add	sp,sp,16
 2dc:	8082                	ret
  for(n = 0; s[n]; n++)
 2de:	4501                	li	a0,0
 2e0:	bfe5                	j	2d8 <strlen+0x20>

00000000000002e2 <memset>:

void*
memset(void *dst, int c, uint n)
{
 2e2:	1141                	add	sp,sp,-16
 2e4:	e422                	sd	s0,8(sp)
 2e6:	0800                	add	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 2e8:	ca19                	beqz	a2,2fe <memset+0x1c>
 2ea:	87aa                	mv	a5,a0
 2ec:	1602                	sll	a2,a2,0x20
 2ee:	9201                	srl	a2,a2,0x20
 2f0:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 2f4:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 2f8:	0785                	add	a5,a5,1
 2fa:	fee79de3          	bne	a5,a4,2f4 <memset+0x12>
  }
  return dst;
}
 2fe:	6422                	ld	s0,8(sp)
 300:	0141                	add	sp,sp,16
 302:	8082                	ret

0000000000000304 <strchr>:

char*
strchr(const char *s, char c)
{
 304:	1141                	add	sp,sp,-16
 306:	e422                	sd	s0,8(sp)
 308:	0800                	add	s0,sp,16
  for(; *s; s++)
 30a:	00054783          	lbu	a5,0(a0)
 30e:	cb99                	beqz	a5,324 <strchr+0x20>
    if(*s == c)
 310:	00f58763          	beq	a1,a5,31e <strchr+0x1a>
  for(; *s; s++)
 314:	0505                	add	a0,a0,1
 316:	00054783          	lbu	a5,0(a0)
 31a:	fbfd                	bnez	a5,310 <strchr+0xc>
      return (char*)s;
  return 0;
 31c:	4501                	li	a0,0
}
 31e:	6422                	ld	s0,8(sp)
 320:	0141                	add	sp,sp,16
 322:	8082                	ret
  return 0;
 324:	4501                	li	a0,0
 326:	bfe5                	j	31e <strchr+0x1a>

0000000000000328 <gets>:

char*
gets(char *buf, int max)
{
 328:	711d                	add	sp,sp,-96
 32a:	ec86                	sd	ra,88(sp)
 32c:	e8a2                	sd	s0,80(sp)
 32e:	e4a6                	sd	s1,72(sp)
 330:	e0ca                	sd	s2,64(sp)
 332:	fc4e                	sd	s3,56(sp)
 334:	f852                	sd	s4,48(sp)
 336:	f456                	sd	s5,40(sp)
 338:	f05a                	sd	s6,32(sp)
 33a:	ec5e                	sd	s7,24(sp)
 33c:	1080                	add	s0,sp,96
 33e:	8baa                	mv	s7,a0
 340:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 342:	892a                	mv	s2,a0
 344:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 346:	4aa9                	li	s5,10
 348:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 34a:	89a6                	mv	s3,s1
 34c:	2485                	addw	s1,s1,1
 34e:	0344d663          	bge	s1,s4,37a <gets+0x52>
    cc = read(0, &c, 1);
 352:	4605                	li	a2,1
 354:	faf40593          	add	a1,s0,-81
 358:	4501                	li	a0,0
 35a:	236000ef          	jal	590 <read>
    if(cc < 1)
 35e:	00a05e63          	blez	a0,37a <gets+0x52>
    buf[i++] = c;
 362:	faf44783          	lbu	a5,-81(s0)
 366:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 36a:	01578763          	beq	a5,s5,378 <gets+0x50>
 36e:	0905                	add	s2,s2,1
 370:	fd679de3          	bne	a5,s6,34a <gets+0x22>
  for(i=0; i+1 < max; ){
 374:	89a6                	mv	s3,s1
 376:	a011                	j	37a <gets+0x52>
 378:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 37a:	99de                	add	s3,s3,s7
 37c:	00098023          	sb	zero,0(s3)
  return buf;
}
 380:	855e                	mv	a0,s7
 382:	60e6                	ld	ra,88(sp)
 384:	6446                	ld	s0,80(sp)
 386:	64a6                	ld	s1,72(sp)
 388:	6906                	ld	s2,64(sp)
 38a:	79e2                	ld	s3,56(sp)
 38c:	7a42                	ld	s4,48(sp)
 38e:	7aa2                	ld	s5,40(sp)
 390:	7b02                	ld	s6,32(sp)
 392:	6be2                	ld	s7,24(sp)
 394:	6125                	add	sp,sp,96
 396:	8082                	ret

0000000000000398 <stat>:

int
stat(const char *n, struct stat *st)
{
 398:	1101                	add	sp,sp,-32
 39a:	ec06                	sd	ra,24(sp)
 39c:	e822                	sd	s0,16(sp)
 39e:	e426                	sd	s1,8(sp)
 3a0:	e04a                	sd	s2,0(sp)
 3a2:	1000                	add	s0,sp,32
 3a4:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 3a6:	4581                	li	a1,0
 3a8:	210000ef          	jal	5b8 <open>
  if(fd < 0)
 3ac:	02054163          	bltz	a0,3ce <stat+0x36>
 3b0:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 3b2:	85ca                	mv	a1,s2
 3b4:	21c000ef          	jal	5d0 <fstat>
 3b8:	892a                	mv	s2,a0
  close(fd);
 3ba:	8526                	mv	a0,s1
 3bc:	1e4000ef          	jal	5a0 <close>
  return r;
}
 3c0:	854a                	mv	a0,s2
 3c2:	60e2                	ld	ra,24(sp)
 3c4:	6442                	ld	s0,16(sp)
 3c6:	64a2                	ld	s1,8(sp)
 3c8:	6902                	ld	s2,0(sp)
 3ca:	6105                	add	sp,sp,32
 3cc:	8082                	ret
    return -1;
 3ce:	597d                	li	s2,-1
 3d0:	bfc5                	j	3c0 <stat+0x28>

00000000000003d2 <atoi>:

int
atoi(const char *s)
{
 3d2:	1141                	add	sp,sp,-16
 3d4:	e422                	sd	s0,8(sp)
 3d6:	0800                	add	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 3d8:	00054683          	lbu	a3,0(a0)
 3dc:	fd06879b          	addw	a5,a3,-48
 3e0:	0ff7f793          	zext.b	a5,a5
 3e4:	4625                	li	a2,9
 3e6:	02f66863          	bltu	a2,a5,416 <atoi+0x44>
 3ea:	872a                	mv	a4,a0
  n = 0;
 3ec:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 3ee:	0705                	add	a4,a4,1
 3f0:	0025179b          	sllw	a5,a0,0x2
 3f4:	9fa9                	addw	a5,a5,a0
 3f6:	0017979b          	sllw	a5,a5,0x1
 3fa:	9fb5                	addw	a5,a5,a3
 3fc:	fd07851b          	addw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 400:	00074683          	lbu	a3,0(a4)
 404:	fd06879b          	addw	a5,a3,-48
 408:	0ff7f793          	zext.b	a5,a5
 40c:	fef671e3          	bgeu	a2,a5,3ee <atoi+0x1c>
  return n;
}
 410:	6422                	ld	s0,8(sp)
 412:	0141                	add	sp,sp,16
 414:	8082                	ret
  n = 0;
 416:	4501                	li	a0,0
 418:	bfe5                	j	410 <atoi+0x3e>

000000000000041a <itoa>:

char * itoa(int num) {
 41a:	1141                	add	sp,sp,-16
 41c:	e422                	sd	s0,8(sp)
 41e:	0800                	add	s0,sp,16
	int i = 0;           // index for string when adding digits
	int start, end;      // used to reverse the digits;
	int isneg = (num < 0); // integer (boolean) indicating num is negative
	char tmpchar;        // temp variable used to swap characters

	if (num == 0) { // zero is a special case
 420:	cd35                	beqz	a0,49c <itoa+0x82>
 422:	00001617          	auipc	a2,0x1
 426:	bfe60613          	add	a2,a2,-1026 # 1020 <str.0>
 42a:	85b2                	mv	a1,a2
 42c:	872a                	mv	a4,a0
	int i = 0;           // index for string when adding digits
 42e:	4781                	li	a5,0
		str[i] = '\0'; // NULL terminate string
		return str; // return with the string, "0"
	}     // None of the rest executes for zero

	while (num != 0) { // not zero, convert each digit
		str[i++] = (num % 10) + '0'; // add ASCII char in reverse order
 430:	4829                	li	a6,10
 432:	88be                	mv	a7,a5
 434:	2785                	addw	a5,a5,1
 436:	030766bb          	remw	a3,a4,a6
 43a:	0306869b          	addw	a3,a3,48
 43e:	00d58023          	sb	a3,0(a1)
		num = num / 10; // go to next digit
 442:	0307473b          	divw	a4,a4,a6
	while (num != 0) { // not zero, convert each digit
 446:	0585                	add	a1,a1,1
 448:	f76d                	bnez	a4,432 <itoa+0x18>
	}

	if (isneg) str[i++] = '-'; // if negative add the minus sign
 44a:	06054463          	bltz	a0,4b2 <itoa+0x98>
	str[i] = '\0'; // NULL terminate the string
 44e:	00001717          	auipc	a4,0x1
 452:	bd270713          	add	a4,a4,-1070 # 1020 <str.0>
 456:	973e                	add	a4,a4,a5
 458:	00070023          	sb	zero,0(a4)

	// now reverse the string
	start = 0; // initialize start and end to the first and last ASCII
	end = i - 1; // character positions (not the NULL)
 45c:	fff7859b          	addw	a1,a5,-1
	while (start < end) { // swap the char at end with the one at start
 460:	02b05763          	blez	a1,48e <itoa+0x74>
 464:	86ba                	mv	a3,a4
 466:	fff7871b          	addw	a4,a5,-1
		tmpchar = str[start];
 46a:	00064783          	lbu	a5,0(a2)
		str[start] = str[end];
 46e:	fff6c503          	lbu	a0,-1(a3)
 472:	00a60023          	sb	a0,0(a2)
		str[end] = tmpchar;
 476:	fef68fa3          	sb	a5,-1(a3)
		start++;
		end--;
 47a:	fff5879b          	addw	a5,a1,-1
 47e:	0007859b          	sext.w	a1,a5
	while (start < end) { // swap the char at end with the one at start
 482:	0605                	add	a2,a2,1
 484:	16fd                	add	a3,a3,-1
 486:	40f707bb          	subw	a5,a4,a5
 48a:	feb7c0e3          	blt	a5,a1,46a <itoa+0x50>
	}
	return str;
}
 48e:	00001517          	auipc	a0,0x1
 492:	b9250513          	add	a0,a0,-1134 # 1020 <str.0>
 496:	6422                	ld	s0,8(sp)
 498:	0141                	add	sp,sp,16
 49a:	8082                	ret
		str[i++] = '0'; // set string to "0"
 49c:	00001797          	auipc	a5,0x1
 4a0:	b8478793          	add	a5,a5,-1148 # 1020 <str.0>
 4a4:	03000713          	li	a4,48
 4a8:	00e78023          	sb	a4,0(a5)
		str[i] = '\0'; // NULL terminate string
 4ac:	000780a3          	sb	zero,1(a5)
		return str; // return with the string, "0"
 4b0:	bff9                	j	48e <itoa+0x74>
	if (isneg) str[i++] = '-'; // if negative add the minus sign
 4b2:	00001717          	auipc	a4,0x1
 4b6:	b6e70713          	add	a4,a4,-1170 # 1020 <str.0>
 4ba:	97ba                	add	a5,a5,a4
 4bc:	02d00713          	li	a4,45
 4c0:	00e78023          	sb	a4,0(a5)
 4c4:	0028879b          	addw	a5,a7,2
 4c8:	b759                	j	44e <itoa+0x34>

00000000000004ca <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 4ca:	1141                	add	sp,sp,-16
 4cc:	e422                	sd	s0,8(sp)
 4ce:	0800                	add	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 4d0:	02b57463          	bgeu	a0,a1,4f8 <memmove+0x2e>
    while(n-- > 0)
 4d4:	00c05f63          	blez	a2,4f2 <memmove+0x28>
 4d8:	1602                	sll	a2,a2,0x20
 4da:	9201                	srl	a2,a2,0x20
 4dc:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 4e0:	872a                	mv	a4,a0
      *dst++ = *src++;
 4e2:	0585                	add	a1,a1,1
 4e4:	0705                	add	a4,a4,1
 4e6:	fff5c683          	lbu	a3,-1(a1)
 4ea:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 4ee:	fee79ae3          	bne	a5,a4,4e2 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 4f2:	6422                	ld	s0,8(sp)
 4f4:	0141                	add	sp,sp,16
 4f6:	8082                	ret
    dst += n;
 4f8:	00c50733          	add	a4,a0,a2
    src += n;
 4fc:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 4fe:	fec05ae3          	blez	a2,4f2 <memmove+0x28>
 502:	fff6079b          	addw	a5,a2,-1
 506:	1782                	sll	a5,a5,0x20
 508:	9381                	srl	a5,a5,0x20
 50a:	fff7c793          	not	a5,a5
 50e:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 510:	15fd                	add	a1,a1,-1
 512:	177d                	add	a4,a4,-1
 514:	0005c683          	lbu	a3,0(a1)
 518:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 51c:	fee79ae3          	bne	a5,a4,510 <memmove+0x46>
 520:	bfc9                	j	4f2 <memmove+0x28>

0000000000000522 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 522:	1141                	add	sp,sp,-16
 524:	e422                	sd	s0,8(sp)
 526:	0800                	add	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 528:	ca05                	beqz	a2,558 <memcmp+0x36>
 52a:	fff6069b          	addw	a3,a2,-1
 52e:	1682                	sll	a3,a3,0x20
 530:	9281                	srl	a3,a3,0x20
 532:	0685                	add	a3,a3,1
 534:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 536:	00054783          	lbu	a5,0(a0)
 53a:	0005c703          	lbu	a4,0(a1)
 53e:	00e79863          	bne	a5,a4,54e <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 542:	0505                	add	a0,a0,1
    p2++;
 544:	0585                	add	a1,a1,1
  while (n-- > 0) {
 546:	fed518e3          	bne	a0,a3,536 <memcmp+0x14>
  }
  return 0;
 54a:	4501                	li	a0,0
 54c:	a019                	j	552 <memcmp+0x30>
      return *p1 - *p2;
 54e:	40e7853b          	subw	a0,a5,a4
}
 552:	6422                	ld	s0,8(sp)
 554:	0141                	add	sp,sp,16
 556:	8082                	ret
  return 0;
 558:	4501                	li	a0,0
 55a:	bfe5                	j	552 <memcmp+0x30>

000000000000055c <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 55c:	1141                	add	sp,sp,-16
 55e:	e406                	sd	ra,8(sp)
 560:	e022                	sd	s0,0(sp)
 562:	0800                	add	s0,sp,16
  return memmove(dst, src, n);
 564:	f67ff0ef          	jal	4ca <memmove>
}
 568:	60a2                	ld	ra,8(sp)
 56a:	6402                	ld	s0,0(sp)
 56c:	0141                	add	sp,sp,16
 56e:	8082                	ret

0000000000000570 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 570:	4885                	li	a7,1
 ecall
 572:	00000073          	ecall
 ret
 576:	8082                	ret

0000000000000578 <exit>:
.global exit
exit:
 li a7, SYS_exit
 578:	4889                	li	a7,2
 ecall
 57a:	00000073          	ecall
 ret
 57e:	8082                	ret

0000000000000580 <wait>:
.global wait
wait:
 li a7, SYS_wait
 580:	488d                	li	a7,3
 ecall
 582:	00000073          	ecall
 ret
 586:	8082                	ret

0000000000000588 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 588:	4891                	li	a7,4
 ecall
 58a:	00000073          	ecall
 ret
 58e:	8082                	ret

0000000000000590 <read>:
.global read
read:
 li a7, SYS_read
 590:	4895                	li	a7,5
 ecall
 592:	00000073          	ecall
 ret
 596:	8082                	ret

0000000000000598 <write>:
.global write
write:
 li a7, SYS_write
 598:	48c1                	li	a7,16
 ecall
 59a:	00000073          	ecall
 ret
 59e:	8082                	ret

00000000000005a0 <close>:
.global close
close:
 li a7, SYS_close
 5a0:	48d5                	li	a7,21
 ecall
 5a2:	00000073          	ecall
 ret
 5a6:	8082                	ret

00000000000005a8 <kill>:
.global kill
kill:
 li a7, SYS_kill
 5a8:	4899                	li	a7,6
 ecall
 5aa:	00000073          	ecall
 ret
 5ae:	8082                	ret

00000000000005b0 <exec>:
.global exec
exec:
 li a7, SYS_exec
 5b0:	489d                	li	a7,7
 ecall
 5b2:	00000073          	ecall
 ret
 5b6:	8082                	ret

00000000000005b8 <open>:
.global open
open:
 li a7, SYS_open
 5b8:	48bd                	li	a7,15
 ecall
 5ba:	00000073          	ecall
 ret
 5be:	8082                	ret

00000000000005c0 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 5c0:	48c5                	li	a7,17
 ecall
 5c2:	00000073          	ecall
 ret
 5c6:	8082                	ret

00000000000005c8 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 5c8:	48c9                	li	a7,18
 ecall
 5ca:	00000073          	ecall
 ret
 5ce:	8082                	ret

00000000000005d0 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 5d0:	48a1                	li	a7,8
 ecall
 5d2:	00000073          	ecall
 ret
 5d6:	8082                	ret

00000000000005d8 <link>:
.global link
link:
 li a7, SYS_link
 5d8:	48cd                	li	a7,19
 ecall
 5da:	00000073          	ecall
 ret
 5de:	8082                	ret

00000000000005e0 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 5e0:	48d1                	li	a7,20
 ecall
 5e2:	00000073          	ecall
 ret
 5e6:	8082                	ret

00000000000005e8 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 5e8:	48a5                	li	a7,9
 ecall
 5ea:	00000073          	ecall
 ret
 5ee:	8082                	ret

00000000000005f0 <dup>:
.global dup
dup:
 li a7, SYS_dup
 5f0:	48a9                	li	a7,10
 ecall
 5f2:	00000073          	ecall
 ret
 5f6:	8082                	ret

00000000000005f8 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 5f8:	48ad                	li	a7,11
 ecall
 5fa:	00000073          	ecall
 ret
 5fe:	8082                	ret

0000000000000600 <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
 600:	48b1                	li	a7,12
 ecall
 602:	00000073          	ecall
 ret
 606:	8082                	ret

0000000000000608 <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
 608:	48b5                	li	a7,13
 ecall
 60a:	00000073          	ecall
 ret
 60e:	8082                	ret

0000000000000610 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 610:	48b9                	li	a7,14
 ecall
 612:	00000073          	ecall
 ret
 616:	8082                	ret

0000000000000618 <nice>:
.global nice
nice:
 li a7, SYS_nice
 618:	48d9                	li	a7,22
 ecall
 61a:	00000073          	ecall
 ret
 61e:	8082                	ret

0000000000000620 <getpri>:
.global getpri
getpri:
 li a7, SYS_getpri
 620:	48dd                	li	a7,23
 ecall
 622:	00000073          	ecall
 ret
 626:	8082                	ret

0000000000000628 <setpri>:
.global setpri
setpri:
 li a7, SYS_setpri
 628:	48e1                	li	a7,24
 ecall
 62a:	00000073          	ecall
 ret
 62e:	8082                	ret

0000000000000630 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 630:	1101                	add	sp,sp,-32
 632:	ec06                	sd	ra,24(sp)
 634:	e822                	sd	s0,16(sp)
 636:	1000                	add	s0,sp,32
 638:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 63c:	4605                	li	a2,1
 63e:	fef40593          	add	a1,s0,-17
 642:	f57ff0ef          	jal	598 <write>
}
 646:	60e2                	ld	ra,24(sp)
 648:	6442                	ld	s0,16(sp)
 64a:	6105                	add	sp,sp,32
 64c:	8082                	ret

000000000000064e <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 64e:	7139                	add	sp,sp,-64
 650:	fc06                	sd	ra,56(sp)
 652:	f822                	sd	s0,48(sp)
 654:	f426                	sd	s1,40(sp)
 656:	f04a                	sd	s2,32(sp)
 658:	ec4e                	sd	s3,24(sp)
 65a:	0080                	add	s0,sp,64
 65c:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 65e:	c299                	beqz	a3,664 <printint+0x16>
 660:	0805c763          	bltz	a1,6ee <printint+0xa0>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
 664:	2581                	sext.w	a1,a1
  neg = 0;
 666:	4881                	li	a7,0
 668:	fc040693          	add	a3,s0,-64
  }

  i = 0;
 66c:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 66e:	2601                	sext.w	a2,a2
 670:	00000517          	auipc	a0,0x0
 674:	53850513          	add	a0,a0,1336 # ba8 <digits>
 678:	883a                	mv	a6,a4
 67a:	2705                	addw	a4,a4,1
 67c:	02c5f7bb          	remuw	a5,a1,a2
 680:	1782                	sll	a5,a5,0x20
 682:	9381                	srl	a5,a5,0x20
 684:	97aa                	add	a5,a5,a0
 686:	0007c783          	lbu	a5,0(a5)
 68a:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 68e:	0005879b          	sext.w	a5,a1
 692:	02c5d5bb          	divuw	a1,a1,a2
 696:	0685                	add	a3,a3,1
 698:	fec7f0e3          	bgeu	a5,a2,678 <printint+0x2a>
  if(neg)
 69c:	00088c63          	beqz	a7,6b4 <printint+0x66>
    buf[i++] = '-';
 6a0:	fd070793          	add	a5,a4,-48
 6a4:	00878733          	add	a4,a5,s0
 6a8:	02d00793          	li	a5,45
 6ac:	fef70823          	sb	a5,-16(a4)
 6b0:	0028071b          	addw	a4,a6,2

  while(--i >= 0)
 6b4:	02e05663          	blez	a4,6e0 <printint+0x92>
 6b8:	fc040793          	add	a5,s0,-64
 6bc:	00e78933          	add	s2,a5,a4
 6c0:	fff78993          	add	s3,a5,-1
 6c4:	99ba                	add	s3,s3,a4
 6c6:	377d                	addw	a4,a4,-1
 6c8:	1702                	sll	a4,a4,0x20
 6ca:	9301                	srl	a4,a4,0x20
 6cc:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 6d0:	fff94583          	lbu	a1,-1(s2)
 6d4:	8526                	mv	a0,s1
 6d6:	f5bff0ef          	jal	630 <putc>
  while(--i >= 0)
 6da:	197d                	add	s2,s2,-1
 6dc:	ff391ae3          	bne	s2,s3,6d0 <printint+0x82>
}
 6e0:	70e2                	ld	ra,56(sp)
 6e2:	7442                	ld	s0,48(sp)
 6e4:	74a2                	ld	s1,40(sp)
 6e6:	7902                	ld	s2,32(sp)
 6e8:	69e2                	ld	s3,24(sp)
 6ea:	6121                	add	sp,sp,64
 6ec:	8082                	ret
    x = -xx;
 6ee:	40b005bb          	negw	a1,a1
    neg = 1;
 6f2:	4885                	li	a7,1
    x = -xx;
 6f4:	bf95                	j	668 <printint+0x1a>

00000000000006f6 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 6f6:	711d                	add	sp,sp,-96
 6f8:	ec86                	sd	ra,88(sp)
 6fa:	e8a2                	sd	s0,80(sp)
 6fc:	e4a6                	sd	s1,72(sp)
 6fe:	e0ca                	sd	s2,64(sp)
 700:	fc4e                	sd	s3,56(sp)
 702:	f852                	sd	s4,48(sp)
 704:	f456                	sd	s5,40(sp)
 706:	f05a                	sd	s6,32(sp)
 708:	ec5e                	sd	s7,24(sp)
 70a:	e862                	sd	s8,16(sp)
 70c:	e466                	sd	s9,8(sp)
 70e:	e06a                	sd	s10,0(sp)
 710:	1080                	add	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 712:	0005c903          	lbu	s2,0(a1)
 716:	24090763          	beqz	s2,964 <vprintf+0x26e>
 71a:	8b2a                	mv	s6,a0
 71c:	8a2e                	mv	s4,a1
 71e:	8bb2                	mv	s7,a2
  state = 0;
 720:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 722:	4481                	li	s1,0
 724:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 726:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 72a:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 72e:	06c00c93          	li	s9,108
 732:	a005                	j	752 <vprintf+0x5c>
        putc(fd, c0);
 734:	85ca                	mv	a1,s2
 736:	855a                	mv	a0,s6
 738:	ef9ff0ef          	jal	630 <putc>
 73c:	a019                	j	742 <vprintf+0x4c>
    } else if(state == '%'){
 73e:	03598263          	beq	s3,s5,762 <vprintf+0x6c>
  for(i = 0; fmt[i]; i++){
 742:	2485                	addw	s1,s1,1
 744:	8726                	mv	a4,s1
 746:	009a07b3          	add	a5,s4,s1
 74a:	0007c903          	lbu	s2,0(a5)
 74e:	20090b63          	beqz	s2,964 <vprintf+0x26e>
    c0 = fmt[i] & 0xff;
 752:	0009079b          	sext.w	a5,s2
    if(state == 0){
 756:	fe0994e3          	bnez	s3,73e <vprintf+0x48>
      if(c0 == '%'){
 75a:	fd579de3          	bne	a5,s5,734 <vprintf+0x3e>
        state = '%';
 75e:	89be                	mv	s3,a5
 760:	b7cd                	j	742 <vprintf+0x4c>
      if(c0) c1 = fmt[i+1] & 0xff;
 762:	c7c9                	beqz	a5,7ec <vprintf+0xf6>
 764:	00ea06b3          	add	a3,s4,a4
 768:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 76c:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 76e:	c681                	beqz	a3,776 <vprintf+0x80>
 770:	9752                	add	a4,a4,s4
 772:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 776:	03878f63          	beq	a5,s8,7b4 <vprintf+0xbe>
      } else if(c0 == 'l' && c1 == 'd'){
 77a:	05978963          	beq	a5,s9,7cc <vprintf+0xd6>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 77e:	07500713          	li	a4,117
 782:	0ee78363          	beq	a5,a4,868 <vprintf+0x172>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 786:	07800713          	li	a4,120
 78a:	12e78563          	beq	a5,a4,8b4 <vprintf+0x1be>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 78e:	07000713          	li	a4,112
 792:	14e78a63          	beq	a5,a4,8e6 <vprintf+0x1f0>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 's'){
 796:	07300713          	li	a4,115
 79a:	18e78863          	beq	a5,a4,92a <vprintf+0x234>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 79e:	02500713          	li	a4,37
 7a2:	04e79563          	bne	a5,a4,7ec <vprintf+0xf6>
        putc(fd, '%');
 7a6:	02500593          	li	a1,37
 7aa:	855a                	mv	a0,s6
 7ac:	e85ff0ef          	jal	630 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c);
      }
#endif
      state = 0;
 7b0:	4981                	li	s3,0
 7b2:	bf41                	j	742 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 1);
 7b4:	008b8913          	add	s2,s7,8
 7b8:	4685                	li	a3,1
 7ba:	4629                	li	a2,10
 7bc:	000ba583          	lw	a1,0(s7)
 7c0:	855a                	mv	a0,s6
 7c2:	e8dff0ef          	jal	64e <printint>
 7c6:	8bca                	mv	s7,s2
      state = 0;
 7c8:	4981                	li	s3,0
 7ca:	bfa5                	j	742 <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'd'){
 7cc:	06400793          	li	a5,100
 7d0:	02f68963          	beq	a3,a5,802 <vprintf+0x10c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 7d4:	06c00793          	li	a5,108
 7d8:	04f68263          	beq	a3,a5,81c <vprintf+0x126>
      } else if(c0 == 'l' && c1 == 'u'){
 7dc:	07500793          	li	a5,117
 7e0:	0af68063          	beq	a3,a5,880 <vprintf+0x18a>
      } else if(c0 == 'l' && c1 == 'x'){
 7e4:	07800793          	li	a5,120
 7e8:	0ef68263          	beq	a3,a5,8cc <vprintf+0x1d6>
        putc(fd, '%');
 7ec:	02500593          	li	a1,37
 7f0:	855a                	mv	a0,s6
 7f2:	e3fff0ef          	jal	630 <putc>
        putc(fd, c0);
 7f6:	85ca                	mv	a1,s2
 7f8:	855a                	mv	a0,s6
 7fa:	e37ff0ef          	jal	630 <putc>
      state = 0;
 7fe:	4981                	li	s3,0
 800:	b789                	j	742 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
 802:	008b8913          	add	s2,s7,8
 806:	4685                	li	a3,1
 808:	4629                	li	a2,10
 80a:	000ba583          	lw	a1,0(s7)
 80e:	855a                	mv	a0,s6
 810:	e3fff0ef          	jal	64e <printint>
        i += 1;
 814:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 816:	8bca                	mv	s7,s2
      state = 0;
 818:	4981                	li	s3,0
        i += 1;
 81a:	b725                	j	742 <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 81c:	06400793          	li	a5,100
 820:	02f60763          	beq	a2,a5,84e <vprintf+0x158>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 824:	07500793          	li	a5,117
 828:	06f60963          	beq	a2,a5,89a <vprintf+0x1a4>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 82c:	07800793          	li	a5,120
 830:	faf61ee3          	bne	a2,a5,7ec <vprintf+0xf6>
        printint(fd, va_arg(ap, uint64), 16, 0);
 834:	008b8913          	add	s2,s7,8
 838:	4681                	li	a3,0
 83a:	4641                	li	a2,16
 83c:	000ba583          	lw	a1,0(s7)
 840:	855a                	mv	a0,s6
 842:	e0dff0ef          	jal	64e <printint>
        i += 2;
 846:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 848:	8bca                	mv	s7,s2
      state = 0;
 84a:	4981                	li	s3,0
        i += 2;
 84c:	bddd                	j	742 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
 84e:	008b8913          	add	s2,s7,8
 852:	4685                	li	a3,1
 854:	4629                	li	a2,10
 856:	000ba583          	lw	a1,0(s7)
 85a:	855a                	mv	a0,s6
 85c:	df3ff0ef          	jal	64e <printint>
        i += 2;
 860:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 862:	8bca                	mv	s7,s2
      state = 0;
 864:	4981                	li	s3,0
        i += 2;
 866:	bdf1                	j	742 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 0);
 868:	008b8913          	add	s2,s7,8
 86c:	4681                	li	a3,0
 86e:	4629                	li	a2,10
 870:	000ba583          	lw	a1,0(s7)
 874:	855a                	mv	a0,s6
 876:	dd9ff0ef          	jal	64e <printint>
 87a:	8bca                	mv	s7,s2
      state = 0;
 87c:	4981                	li	s3,0
 87e:	b5d1                	j	742 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
 880:	008b8913          	add	s2,s7,8
 884:	4681                	li	a3,0
 886:	4629                	li	a2,10
 888:	000ba583          	lw	a1,0(s7)
 88c:	855a                	mv	a0,s6
 88e:	dc1ff0ef          	jal	64e <printint>
        i += 1;
 892:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 894:	8bca                	mv	s7,s2
      state = 0;
 896:	4981                	li	s3,0
        i += 1;
 898:	b56d                	j	742 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
 89a:	008b8913          	add	s2,s7,8
 89e:	4681                	li	a3,0
 8a0:	4629                	li	a2,10
 8a2:	000ba583          	lw	a1,0(s7)
 8a6:	855a                	mv	a0,s6
 8a8:	da7ff0ef          	jal	64e <printint>
        i += 2;
 8ac:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 8ae:	8bca                	mv	s7,s2
      state = 0;
 8b0:	4981                	li	s3,0
        i += 2;
 8b2:	bd41                	j	742 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 16, 0);
 8b4:	008b8913          	add	s2,s7,8
 8b8:	4681                	li	a3,0
 8ba:	4641                	li	a2,16
 8bc:	000ba583          	lw	a1,0(s7)
 8c0:	855a                	mv	a0,s6
 8c2:	d8dff0ef          	jal	64e <printint>
 8c6:	8bca                	mv	s7,s2
      state = 0;
 8c8:	4981                	li	s3,0
 8ca:	bda5                	j	742 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 16, 0);
 8cc:	008b8913          	add	s2,s7,8
 8d0:	4681                	li	a3,0
 8d2:	4641                	li	a2,16
 8d4:	000ba583          	lw	a1,0(s7)
 8d8:	855a                	mv	a0,s6
 8da:	d75ff0ef          	jal	64e <printint>
        i += 1;
 8de:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 8e0:	8bca                	mv	s7,s2
      state = 0;
 8e2:	4981                	li	s3,0
        i += 1;
 8e4:	bdb9                	j	742 <vprintf+0x4c>
        printptr(fd, va_arg(ap, uint64));
 8e6:	008b8d13          	add	s10,s7,8
 8ea:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 8ee:	03000593          	li	a1,48
 8f2:	855a                	mv	a0,s6
 8f4:	d3dff0ef          	jal	630 <putc>
  putc(fd, 'x');
 8f8:	07800593          	li	a1,120
 8fc:	855a                	mv	a0,s6
 8fe:	d33ff0ef          	jal	630 <putc>
 902:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 904:	00000b97          	auipc	s7,0x0
 908:	2a4b8b93          	add	s7,s7,676 # ba8 <digits>
 90c:	03c9d793          	srl	a5,s3,0x3c
 910:	97de                	add	a5,a5,s7
 912:	0007c583          	lbu	a1,0(a5)
 916:	855a                	mv	a0,s6
 918:	d19ff0ef          	jal	630 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 91c:	0992                	sll	s3,s3,0x4
 91e:	397d                	addw	s2,s2,-1
 920:	fe0916e3          	bnez	s2,90c <vprintf+0x216>
        printptr(fd, va_arg(ap, uint64));
 924:	8bea                	mv	s7,s10
      state = 0;
 926:	4981                	li	s3,0
 928:	bd29                	j	742 <vprintf+0x4c>
        if((s = va_arg(ap, char*)) == 0)
 92a:	008b8993          	add	s3,s7,8
 92e:	000bb903          	ld	s2,0(s7)
 932:	00090f63          	beqz	s2,950 <vprintf+0x25a>
        for(; *s; s++)
 936:	00094583          	lbu	a1,0(s2)
 93a:	c195                	beqz	a1,95e <vprintf+0x268>
          putc(fd, *s);
 93c:	855a                	mv	a0,s6
 93e:	cf3ff0ef          	jal	630 <putc>
        for(; *s; s++)
 942:	0905                	add	s2,s2,1
 944:	00094583          	lbu	a1,0(s2)
 948:	f9f5                	bnez	a1,93c <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 94a:	8bce                	mv	s7,s3
      state = 0;
 94c:	4981                	li	s3,0
 94e:	bbd5                	j	742 <vprintf+0x4c>
          s = "(null)";
 950:	00000917          	auipc	s2,0x0
 954:	25090913          	add	s2,s2,592 # ba0 <malloc+0x142>
        for(; *s; s++)
 958:	02800593          	li	a1,40
 95c:	b7c5                	j	93c <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 95e:	8bce                	mv	s7,s3
      state = 0;
 960:	4981                	li	s3,0
 962:	b3c5                	j	742 <vprintf+0x4c>
    }
  }
}
 964:	60e6                	ld	ra,88(sp)
 966:	6446                	ld	s0,80(sp)
 968:	64a6                	ld	s1,72(sp)
 96a:	6906                	ld	s2,64(sp)
 96c:	79e2                	ld	s3,56(sp)
 96e:	7a42                	ld	s4,48(sp)
 970:	7aa2                	ld	s5,40(sp)
 972:	7b02                	ld	s6,32(sp)
 974:	6be2                	ld	s7,24(sp)
 976:	6c42                	ld	s8,16(sp)
 978:	6ca2                	ld	s9,8(sp)
 97a:	6d02                	ld	s10,0(sp)
 97c:	6125                	add	sp,sp,96
 97e:	8082                	ret

0000000000000980 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 980:	715d                	add	sp,sp,-80
 982:	ec06                	sd	ra,24(sp)
 984:	e822                	sd	s0,16(sp)
 986:	1000                	add	s0,sp,32
 988:	e010                	sd	a2,0(s0)
 98a:	e414                	sd	a3,8(s0)
 98c:	e818                	sd	a4,16(s0)
 98e:	ec1c                	sd	a5,24(s0)
 990:	03043023          	sd	a6,32(s0)
 994:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 998:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 99c:	8622                	mv	a2,s0
 99e:	d59ff0ef          	jal	6f6 <vprintf>
}
 9a2:	60e2                	ld	ra,24(sp)
 9a4:	6442                	ld	s0,16(sp)
 9a6:	6161                	add	sp,sp,80
 9a8:	8082                	ret

00000000000009aa <printf>:

void
printf(const char *fmt, ...)
{
 9aa:	711d                	add	sp,sp,-96
 9ac:	ec06                	sd	ra,24(sp)
 9ae:	e822                	sd	s0,16(sp)
 9b0:	1000                	add	s0,sp,32
 9b2:	e40c                	sd	a1,8(s0)
 9b4:	e810                	sd	a2,16(s0)
 9b6:	ec14                	sd	a3,24(s0)
 9b8:	f018                	sd	a4,32(s0)
 9ba:	f41c                	sd	a5,40(s0)
 9bc:	03043823          	sd	a6,48(s0)
 9c0:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 9c4:	00840613          	add	a2,s0,8
 9c8:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 9cc:	85aa                	mv	a1,a0
 9ce:	4505                	li	a0,1
 9d0:	d27ff0ef          	jal	6f6 <vprintf>
}
 9d4:	60e2                	ld	ra,24(sp)
 9d6:	6442                	ld	s0,16(sp)
 9d8:	6125                	add	sp,sp,96
 9da:	8082                	ret

00000000000009dc <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 9dc:	1141                	add	sp,sp,-16
 9de:	e422                	sd	s0,8(sp)
 9e0:	0800                	add	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 9e2:	ff050693          	add	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9e6:	00000797          	auipc	a5,0x0
 9ea:	61a7b783          	ld	a5,1562(a5) # 1000 <freep>
 9ee:	a02d                	j	a18 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 9f0:	4618                	lw	a4,8(a2)
 9f2:	9f2d                	addw	a4,a4,a1
 9f4:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 9f8:	6398                	ld	a4,0(a5)
 9fa:	6310                	ld	a2,0(a4)
 9fc:	a83d                	j	a3a <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 9fe:	ff852703          	lw	a4,-8(a0)
 a02:	9f31                	addw	a4,a4,a2
 a04:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 a06:	ff053683          	ld	a3,-16(a0)
 a0a:	a091                	j	a4e <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a0c:	6398                	ld	a4,0(a5)
 a0e:	00e7e463          	bltu	a5,a4,a16 <free+0x3a>
 a12:	00e6ea63          	bltu	a3,a4,a26 <free+0x4a>
{
 a16:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a18:	fed7fae3          	bgeu	a5,a3,a0c <free+0x30>
 a1c:	6398                	ld	a4,0(a5)
 a1e:	00e6e463          	bltu	a3,a4,a26 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a22:	fee7eae3          	bltu	a5,a4,a16 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 a26:	ff852583          	lw	a1,-8(a0)
 a2a:	6390                	ld	a2,0(a5)
 a2c:	02059813          	sll	a6,a1,0x20
 a30:	01c85713          	srl	a4,a6,0x1c
 a34:	9736                	add	a4,a4,a3
 a36:	fae60de3          	beq	a2,a4,9f0 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 a3a:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 a3e:	4790                	lw	a2,8(a5)
 a40:	02061593          	sll	a1,a2,0x20
 a44:	01c5d713          	srl	a4,a1,0x1c
 a48:	973e                	add	a4,a4,a5
 a4a:	fae68ae3          	beq	a3,a4,9fe <free+0x22>
    p->s.ptr = bp->s.ptr;
 a4e:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 a50:	00000717          	auipc	a4,0x0
 a54:	5af73823          	sd	a5,1456(a4) # 1000 <freep>
}
 a58:	6422                	ld	s0,8(sp)
 a5a:	0141                	add	sp,sp,16
 a5c:	8082                	ret

0000000000000a5e <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 a5e:	7139                	add	sp,sp,-64
 a60:	fc06                	sd	ra,56(sp)
 a62:	f822                	sd	s0,48(sp)
 a64:	f426                	sd	s1,40(sp)
 a66:	f04a                	sd	s2,32(sp)
 a68:	ec4e                	sd	s3,24(sp)
 a6a:	e852                	sd	s4,16(sp)
 a6c:	e456                	sd	s5,8(sp)
 a6e:	e05a                	sd	s6,0(sp)
 a70:	0080                	add	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 a72:	02051493          	sll	s1,a0,0x20
 a76:	9081                	srl	s1,s1,0x20
 a78:	04bd                	add	s1,s1,15
 a7a:	8091                	srl	s1,s1,0x4
 a7c:	0014899b          	addw	s3,s1,1
 a80:	0485                	add	s1,s1,1
  if((prevp = freep) == 0){
 a82:	00000517          	auipc	a0,0x0
 a86:	57e53503          	ld	a0,1406(a0) # 1000 <freep>
 a8a:	c515                	beqz	a0,ab6 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a8c:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a8e:	4798                	lw	a4,8(a5)
 a90:	02977f63          	bgeu	a4,s1,ace <malloc+0x70>
  if(nu < 4096)
 a94:	8a4e                	mv	s4,s3
 a96:	0009871b          	sext.w	a4,s3
 a9a:	6685                	lui	a3,0x1
 a9c:	00d77363          	bgeu	a4,a3,aa2 <malloc+0x44>
 aa0:	6a05                	lui	s4,0x1
 aa2:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 aa6:	004a1a1b          	sllw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 aaa:	00000917          	auipc	s2,0x0
 aae:	55690913          	add	s2,s2,1366 # 1000 <freep>
  if(p == (char*)-1)
 ab2:	5afd                	li	s5,-1
 ab4:	a885                	j	b24 <malloc+0xc6>
    base.s.ptr = freep = prevp = &base;
 ab6:	00000797          	auipc	a5,0x0
 aba:	58278793          	add	a5,a5,1410 # 1038 <base>
 abe:	00000717          	auipc	a4,0x0
 ac2:	54f73123          	sd	a5,1346(a4) # 1000 <freep>
 ac6:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 ac8:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 acc:	b7e1                	j	a94 <malloc+0x36>
      if(p->s.size == nunits)
 ace:	02e48c63          	beq	s1,a4,b06 <malloc+0xa8>
        p->s.size -= nunits;
 ad2:	4137073b          	subw	a4,a4,s3
 ad6:	c798                	sw	a4,8(a5)
        p += p->s.size;
 ad8:	02071693          	sll	a3,a4,0x20
 adc:	01c6d713          	srl	a4,a3,0x1c
 ae0:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 ae2:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 ae6:	00000717          	auipc	a4,0x0
 aea:	50a73d23          	sd	a0,1306(a4) # 1000 <freep>
      return (void*)(p + 1);
 aee:	01078513          	add	a0,a5,16
      if((p = morecore(nunits)) == 0)
        return 0;
  }
}
 af2:	70e2                	ld	ra,56(sp)
 af4:	7442                	ld	s0,48(sp)
 af6:	74a2                	ld	s1,40(sp)
 af8:	7902                	ld	s2,32(sp)
 afa:	69e2                	ld	s3,24(sp)
 afc:	6a42                	ld	s4,16(sp)
 afe:	6aa2                	ld	s5,8(sp)
 b00:	6b02                	ld	s6,0(sp)
 b02:	6121                	add	sp,sp,64
 b04:	8082                	ret
        prevp->s.ptr = p->s.ptr;
 b06:	6398                	ld	a4,0(a5)
 b08:	e118                	sd	a4,0(a0)
 b0a:	bff1                	j	ae6 <malloc+0x88>
  hp->s.size = nu;
 b0c:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 b10:	0541                	add	a0,a0,16
 b12:	ecbff0ef          	jal	9dc <free>
  return freep;
 b16:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 b1a:	dd61                	beqz	a0,af2 <malloc+0x94>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 b1c:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 b1e:	4798                	lw	a4,8(a5)
 b20:	fa9777e3          	bgeu	a4,s1,ace <malloc+0x70>
    if(p == freep)
 b24:	00093703          	ld	a4,0(s2)
 b28:	853e                	mv	a0,a5
 b2a:	fef719e3          	bne	a4,a5,b1c <malloc+0xbe>
  p = sbrk(nu * sizeof(Header));
 b2e:	8552                	mv	a0,s4
 b30:	ad1ff0ef          	jal	600 <sbrk>
  if(p == (char*)-1)
 b34:	fd551ce3          	bne	a0,s5,b0c <malloc+0xae>
        return 0;
 b38:	4501                	li	a0,0
 b3a:	bf65                	j	af2 <malloc+0x94>
