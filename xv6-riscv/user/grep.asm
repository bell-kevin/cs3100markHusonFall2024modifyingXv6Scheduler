
user/_grep:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <matchstar>:
  return 0;
}

// matchstar: search for c*re at beginning of text
int matchstar(int c, char *re, char *text)
{
   0:	7179                	add	sp,sp,-48
   2:	f406                	sd	ra,40(sp)
   4:	f022                	sd	s0,32(sp)
   6:	ec26                	sd	s1,24(sp)
   8:	e84a                	sd	s2,16(sp)
   a:	e44e                	sd	s3,8(sp)
   c:	e052                	sd	s4,0(sp)
   e:	1800                	add	s0,sp,48
  10:	892a                	mv	s2,a0
  12:	89ae                	mv	s3,a1
  14:	84b2                	mv	s1,a2
  do{  // a * matches zero or more instances
    if(matchhere(re, text))
      return 1;
  }while(*text!='\0' && (*text++==c || c=='.'));
  16:	02e00a13          	li	s4,46
    if(matchhere(re, text))
  1a:	85a6                	mv	a1,s1
  1c:	854e                	mv	a0,s3
  1e:	02c000ef          	jal	4a <matchhere>
  22:	e919                	bnez	a0,38 <matchstar+0x38>
  }while(*text!='\0' && (*text++==c || c=='.'));
  24:	0004c783          	lbu	a5,0(s1)
  28:	cb89                	beqz	a5,3a <matchstar+0x3a>
  2a:	0485                	add	s1,s1,1
  2c:	2781                	sext.w	a5,a5
  2e:	ff2786e3          	beq	a5,s2,1a <matchstar+0x1a>
  32:	ff4904e3          	beq	s2,s4,1a <matchstar+0x1a>
  36:	a011                	j	3a <matchstar+0x3a>
      return 1;
  38:	4505                	li	a0,1
  return 0;
}
  3a:	70a2                	ld	ra,40(sp)
  3c:	7402                	ld	s0,32(sp)
  3e:	64e2                	ld	s1,24(sp)
  40:	6942                	ld	s2,16(sp)
  42:	69a2                	ld	s3,8(sp)
  44:	6a02                	ld	s4,0(sp)
  46:	6145                	add	sp,sp,48
  48:	8082                	ret

000000000000004a <matchhere>:
  if(re[0] == '\0')
  4a:	00054703          	lbu	a4,0(a0)
  4e:	c73d                	beqz	a4,bc <matchhere+0x72>
{
  50:	1141                	add	sp,sp,-16
  52:	e406                	sd	ra,8(sp)
  54:	e022                	sd	s0,0(sp)
  56:	0800                	add	s0,sp,16
  58:	87aa                	mv	a5,a0
  if(re[1] == '*')
  5a:	00154683          	lbu	a3,1(a0)
  5e:	02a00613          	li	a2,42
  62:	02c68563          	beq	a3,a2,8c <matchhere+0x42>
  if(re[0] == '$' && re[1] == '\0')
  66:	02400613          	li	a2,36
  6a:	02c70863          	beq	a4,a2,9a <matchhere+0x50>
  if(*text!='\0' && (re[0]=='.' || re[0]==*text))
  6e:	0005c683          	lbu	a3,0(a1)
  return 0;
  72:	4501                	li	a0,0
  if(*text!='\0' && (re[0]=='.' || re[0]==*text))
  74:	ca81                	beqz	a3,84 <matchhere+0x3a>
  76:	02e00613          	li	a2,46
  7a:	02c70b63          	beq	a4,a2,b0 <matchhere+0x66>
  return 0;
  7e:	4501                	li	a0,0
  if(*text!='\0' && (re[0]=='.' || re[0]==*text))
  80:	02d70863          	beq	a4,a3,b0 <matchhere+0x66>
}
  84:	60a2                	ld	ra,8(sp)
  86:	6402                	ld	s0,0(sp)
  88:	0141                	add	sp,sp,16
  8a:	8082                	ret
    return matchstar(re[0], re+2, text);
  8c:	862e                	mv	a2,a1
  8e:	00250593          	add	a1,a0,2
  92:	853a                	mv	a0,a4
  94:	f6dff0ef          	jal	0 <matchstar>
  98:	b7f5                	j	84 <matchhere+0x3a>
  if(re[0] == '$' && re[1] == '\0')
  9a:	c691                	beqz	a3,a6 <matchhere+0x5c>
  if(*text!='\0' && (re[0]=='.' || re[0]==*text))
  9c:	0005c683          	lbu	a3,0(a1)
  a0:	fef9                	bnez	a3,7e <matchhere+0x34>
  return 0;
  a2:	4501                	li	a0,0
  a4:	b7c5                	j	84 <matchhere+0x3a>
    return *text == '\0';
  a6:	0005c503          	lbu	a0,0(a1)
  aa:	00153513          	seqz	a0,a0
  ae:	bfd9                	j	84 <matchhere+0x3a>
    return matchhere(re+1, text+1);
  b0:	0585                	add	a1,a1,1
  b2:	00178513          	add	a0,a5,1
  b6:	f95ff0ef          	jal	4a <matchhere>
  ba:	b7e9                	j	84 <matchhere+0x3a>
    return 1;
  bc:	4505                	li	a0,1
}
  be:	8082                	ret

00000000000000c0 <match>:
{
  c0:	1101                	add	sp,sp,-32
  c2:	ec06                	sd	ra,24(sp)
  c4:	e822                	sd	s0,16(sp)
  c6:	e426                	sd	s1,8(sp)
  c8:	e04a                	sd	s2,0(sp)
  ca:	1000                	add	s0,sp,32
  cc:	892a                	mv	s2,a0
  ce:	84ae                	mv	s1,a1
  if(re[0] == '^')
  d0:	00054703          	lbu	a4,0(a0)
  d4:	05e00793          	li	a5,94
  d8:	00f70c63          	beq	a4,a5,f0 <match+0x30>
    if(matchhere(re, text))
  dc:	85a6                	mv	a1,s1
  de:	854a                	mv	a0,s2
  e0:	f6bff0ef          	jal	4a <matchhere>
  e4:	e911                	bnez	a0,f8 <match+0x38>
  }while(*text++ != '\0');
  e6:	0485                	add	s1,s1,1
  e8:	fff4c783          	lbu	a5,-1(s1)
  ec:	fbe5                	bnez	a5,dc <match+0x1c>
  ee:	a031                	j	fa <match+0x3a>
    return matchhere(re+1, text);
  f0:	0505                	add	a0,a0,1
  f2:	f59ff0ef          	jal	4a <matchhere>
  f6:	a011                	j	fa <match+0x3a>
      return 1;
  f8:	4505                	li	a0,1
}
  fa:	60e2                	ld	ra,24(sp)
  fc:	6442                	ld	s0,16(sp)
  fe:	64a2                	ld	s1,8(sp)
 100:	6902                	ld	s2,0(sp)
 102:	6105                	add	sp,sp,32
 104:	8082                	ret

0000000000000106 <grep>:
{
 106:	715d                	add	sp,sp,-80
 108:	e486                	sd	ra,72(sp)
 10a:	e0a2                	sd	s0,64(sp)
 10c:	fc26                	sd	s1,56(sp)
 10e:	f84a                	sd	s2,48(sp)
 110:	f44e                	sd	s3,40(sp)
 112:	f052                	sd	s4,32(sp)
 114:	ec56                	sd	s5,24(sp)
 116:	e85a                	sd	s6,16(sp)
 118:	e45e                	sd	s7,8(sp)
 11a:	e062                	sd	s8,0(sp)
 11c:	0880                	add	s0,sp,80
 11e:	89aa                	mv	s3,a0
 120:	8b2e                	mv	s6,a1
  m = 0;
 122:	4a01                	li	s4,0
  while((n = read(fd, buf+m, sizeof(buf)-m-1)) > 0){
 124:	3ff00b93          	li	s7,1023
 128:	00001a97          	auipc	s5,0x1
 12c:	ee8a8a93          	add	s5,s5,-280 # 1010 <buf>
 130:	a835                	j	16c <grep+0x66>
      p = q+1;
 132:	00148913          	add	s2,s1,1
    while((q = strchr(p, '\n')) != 0){
 136:	45a9                	li	a1,10
 138:	854a                	mv	a0,s2
 13a:	1c6000ef          	jal	300 <strchr>
 13e:	84aa                	mv	s1,a0
 140:	c505                	beqz	a0,168 <grep+0x62>
      *q = 0;
 142:	00048023          	sb	zero,0(s1)
      if(match(pattern, p)){
 146:	85ca                	mv	a1,s2
 148:	854e                	mv	a0,s3
 14a:	f77ff0ef          	jal	c0 <match>
 14e:	d175                	beqz	a0,132 <grep+0x2c>
        *q = '\n';
 150:	47a9                	li	a5,10
 152:	00f48023          	sb	a5,0(s1)
        write(1, p, q+1 - p);
 156:	00148613          	add	a2,s1,1
 15a:	4126063b          	subw	a2,a2,s2
 15e:	85ca                	mv	a1,s2
 160:	4505                	li	a0,1
 162:	432000ef          	jal	594 <write>
 166:	b7f1                	j	132 <grep+0x2c>
    if(m > 0){
 168:	03404563          	bgtz	s4,192 <grep+0x8c>
  while((n = read(fd, buf+m, sizeof(buf)-m-1)) > 0){
 16c:	414b863b          	subw	a2,s7,s4
 170:	014a85b3          	add	a1,s5,s4
 174:	855a                	mv	a0,s6
 176:	416000ef          	jal	58c <read>
 17a:	02a05963          	blez	a0,1ac <grep+0xa6>
    m += n;
 17e:	00aa0c3b          	addw	s8,s4,a0
 182:	000c0a1b          	sext.w	s4,s8
    buf[m] = '\0';
 186:	014a87b3          	add	a5,s5,s4
 18a:	00078023          	sb	zero,0(a5)
    p = buf;
 18e:	8956                	mv	s2,s5
    while((q = strchr(p, '\n')) != 0){
 190:	b75d                	j	136 <grep+0x30>
      m -= p - buf;
 192:	00001517          	auipc	a0,0x1
 196:	e7e50513          	add	a0,a0,-386 # 1010 <buf>
 19a:	40a90a33          	sub	s4,s2,a0
 19e:	414c0a3b          	subw	s4,s8,s4
      memmove(buf, p, m);
 1a2:	8652                	mv	a2,s4
 1a4:	85ca                	mv	a1,s2
 1a6:	320000ef          	jal	4c6 <memmove>
 1aa:	b7c9                	j	16c <grep+0x66>
}
 1ac:	60a6                	ld	ra,72(sp)
 1ae:	6406                	ld	s0,64(sp)
 1b0:	74e2                	ld	s1,56(sp)
 1b2:	7942                	ld	s2,48(sp)
 1b4:	79a2                	ld	s3,40(sp)
 1b6:	7a02                	ld	s4,32(sp)
 1b8:	6ae2                	ld	s5,24(sp)
 1ba:	6b42                	ld	s6,16(sp)
 1bc:	6ba2                	ld	s7,8(sp)
 1be:	6c02                	ld	s8,0(sp)
 1c0:	6161                	add	sp,sp,80
 1c2:	8082                	ret

00000000000001c4 <main>:
{
 1c4:	7179                	add	sp,sp,-48
 1c6:	f406                	sd	ra,40(sp)
 1c8:	f022                	sd	s0,32(sp)
 1ca:	ec26                	sd	s1,24(sp)
 1cc:	e84a                	sd	s2,16(sp)
 1ce:	e44e                	sd	s3,8(sp)
 1d0:	e052                	sd	s4,0(sp)
 1d2:	1800                	add	s0,sp,48
  if(argc <= 1){
 1d4:	4785                	li	a5,1
 1d6:	04a7d663          	bge	a5,a0,222 <main+0x5e>
  pattern = argv[1];
 1da:	0085ba03          	ld	s4,8(a1)
  if(argc <= 2){
 1de:	4789                	li	a5,2
 1e0:	04a7db63          	bge	a5,a0,236 <main+0x72>
 1e4:	01058913          	add	s2,a1,16
 1e8:	ffd5099b          	addw	s3,a0,-3
 1ec:	02099793          	sll	a5,s3,0x20
 1f0:	01d7d993          	srl	s3,a5,0x1d
 1f4:	05e1                	add	a1,a1,24
 1f6:	99ae                	add	s3,s3,a1
    if((fd = open(argv[i], O_RDONLY)) < 0){
 1f8:	4581                	li	a1,0
 1fa:	00093503          	ld	a0,0(s2)
 1fe:	3b6000ef          	jal	5b4 <open>
 202:	84aa                	mv	s1,a0
 204:	04054063          	bltz	a0,244 <main+0x80>
    grep(pattern, fd);
 208:	85aa                	mv	a1,a0
 20a:	8552                	mv	a0,s4
 20c:	efbff0ef          	jal	106 <grep>
    close(fd);
 210:	8526                	mv	a0,s1
 212:	38a000ef          	jal	59c <close>
  for(i = 2; i < argc; i++){
 216:	0921                	add	s2,s2,8
 218:	ff3910e3          	bne	s2,s3,1f8 <main+0x34>
  exit(0);
 21c:	4501                	li	a0,0
 21e:	356000ef          	jal	574 <exit>
    fprintf(2, "usage: grep pattern [file ...]\n");
 222:	00001597          	auipc	a1,0x1
 226:	91e58593          	add	a1,a1,-1762 # b40 <malloc+0xe6>
 22a:	4509                	li	a0,2
 22c:	750000ef          	jal	97c <fprintf>
    exit(1);
 230:	4505                	li	a0,1
 232:	342000ef          	jal	574 <exit>
    grep(pattern, 0);
 236:	4581                	li	a1,0
 238:	8552                	mv	a0,s4
 23a:	ecdff0ef          	jal	106 <grep>
    exit(0);
 23e:	4501                	li	a0,0
 240:	334000ef          	jal	574 <exit>
      printf("grep: cannot open %s\n", argv[i]);
 244:	00093583          	ld	a1,0(s2)
 248:	00001517          	auipc	a0,0x1
 24c:	91850513          	add	a0,a0,-1768 # b60 <malloc+0x106>
 250:	756000ef          	jal	9a6 <printf>
      exit(1);
 254:	4505                	li	a0,1
 256:	31e000ef          	jal	574 <exit>

000000000000025a <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start()
{
 25a:	1141                	add	sp,sp,-16
 25c:	e406                	sd	ra,8(sp)
 25e:	e022                	sd	s0,0(sp)
 260:	0800                	add	s0,sp,16
  extern int main();
  main();
 262:	f63ff0ef          	jal	1c4 <main>
  exit(0);
 266:	4501                	li	a0,0
 268:	30c000ef          	jal	574 <exit>

000000000000026c <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 26c:	1141                	add	sp,sp,-16
 26e:	e422                	sd	s0,8(sp)
 270:	0800                	add	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 272:	87aa                	mv	a5,a0
 274:	0585                	add	a1,a1,1
 276:	0785                	add	a5,a5,1
 278:	fff5c703          	lbu	a4,-1(a1)
 27c:	fee78fa3          	sb	a4,-1(a5)
 280:	fb75                	bnez	a4,274 <strcpy+0x8>
    ;
  return os;
}
 282:	6422                	ld	s0,8(sp)
 284:	0141                	add	sp,sp,16
 286:	8082                	ret

0000000000000288 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 288:	1141                	add	sp,sp,-16
 28a:	e422                	sd	s0,8(sp)
 28c:	0800                	add	s0,sp,16
  while(*p && *p == *q)
 28e:	00054783          	lbu	a5,0(a0)
 292:	cb91                	beqz	a5,2a6 <strcmp+0x1e>
 294:	0005c703          	lbu	a4,0(a1)
 298:	00f71763          	bne	a4,a5,2a6 <strcmp+0x1e>
    p++, q++;
 29c:	0505                	add	a0,a0,1
 29e:	0585                	add	a1,a1,1
  while(*p && *p == *q)
 2a0:	00054783          	lbu	a5,0(a0)
 2a4:	fbe5                	bnez	a5,294 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 2a6:	0005c503          	lbu	a0,0(a1)
}
 2aa:	40a7853b          	subw	a0,a5,a0
 2ae:	6422                	ld	s0,8(sp)
 2b0:	0141                	add	sp,sp,16
 2b2:	8082                	ret

00000000000002b4 <strlen>:

uint
strlen(const char *s)
{
 2b4:	1141                	add	sp,sp,-16
 2b6:	e422                	sd	s0,8(sp)
 2b8:	0800                	add	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 2ba:	00054783          	lbu	a5,0(a0)
 2be:	cf91                	beqz	a5,2da <strlen+0x26>
 2c0:	0505                	add	a0,a0,1
 2c2:	87aa                	mv	a5,a0
 2c4:	86be                	mv	a3,a5
 2c6:	0785                	add	a5,a5,1
 2c8:	fff7c703          	lbu	a4,-1(a5)
 2cc:	ff65                	bnez	a4,2c4 <strlen+0x10>
 2ce:	40a6853b          	subw	a0,a3,a0
 2d2:	2505                	addw	a0,a0,1
    ;
  return n;
}
 2d4:	6422                	ld	s0,8(sp)
 2d6:	0141                	add	sp,sp,16
 2d8:	8082                	ret
  for(n = 0; s[n]; n++)
 2da:	4501                	li	a0,0
 2dc:	bfe5                	j	2d4 <strlen+0x20>

00000000000002de <memset>:

void*
memset(void *dst, int c, uint n)
{
 2de:	1141                	add	sp,sp,-16
 2e0:	e422                	sd	s0,8(sp)
 2e2:	0800                	add	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 2e4:	ca19                	beqz	a2,2fa <memset+0x1c>
 2e6:	87aa                	mv	a5,a0
 2e8:	1602                	sll	a2,a2,0x20
 2ea:	9201                	srl	a2,a2,0x20
 2ec:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 2f0:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 2f4:	0785                	add	a5,a5,1
 2f6:	fee79de3          	bne	a5,a4,2f0 <memset+0x12>
  }
  return dst;
}
 2fa:	6422                	ld	s0,8(sp)
 2fc:	0141                	add	sp,sp,16
 2fe:	8082                	ret

0000000000000300 <strchr>:

char*
strchr(const char *s, char c)
{
 300:	1141                	add	sp,sp,-16
 302:	e422                	sd	s0,8(sp)
 304:	0800                	add	s0,sp,16
  for(; *s; s++)
 306:	00054783          	lbu	a5,0(a0)
 30a:	cb99                	beqz	a5,320 <strchr+0x20>
    if(*s == c)
 30c:	00f58763          	beq	a1,a5,31a <strchr+0x1a>
  for(; *s; s++)
 310:	0505                	add	a0,a0,1
 312:	00054783          	lbu	a5,0(a0)
 316:	fbfd                	bnez	a5,30c <strchr+0xc>
      return (char*)s;
  return 0;
 318:	4501                	li	a0,0
}
 31a:	6422                	ld	s0,8(sp)
 31c:	0141                	add	sp,sp,16
 31e:	8082                	ret
  return 0;
 320:	4501                	li	a0,0
 322:	bfe5                	j	31a <strchr+0x1a>

0000000000000324 <gets>:

char*
gets(char *buf, int max)
{
 324:	711d                	add	sp,sp,-96
 326:	ec86                	sd	ra,88(sp)
 328:	e8a2                	sd	s0,80(sp)
 32a:	e4a6                	sd	s1,72(sp)
 32c:	e0ca                	sd	s2,64(sp)
 32e:	fc4e                	sd	s3,56(sp)
 330:	f852                	sd	s4,48(sp)
 332:	f456                	sd	s5,40(sp)
 334:	f05a                	sd	s6,32(sp)
 336:	ec5e                	sd	s7,24(sp)
 338:	1080                	add	s0,sp,96
 33a:	8baa                	mv	s7,a0
 33c:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 33e:	892a                	mv	s2,a0
 340:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 342:	4aa9                	li	s5,10
 344:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 346:	89a6                	mv	s3,s1
 348:	2485                	addw	s1,s1,1
 34a:	0344d663          	bge	s1,s4,376 <gets+0x52>
    cc = read(0, &c, 1);
 34e:	4605                	li	a2,1
 350:	faf40593          	add	a1,s0,-81
 354:	4501                	li	a0,0
 356:	236000ef          	jal	58c <read>
    if(cc < 1)
 35a:	00a05e63          	blez	a0,376 <gets+0x52>
    buf[i++] = c;
 35e:	faf44783          	lbu	a5,-81(s0)
 362:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 366:	01578763          	beq	a5,s5,374 <gets+0x50>
 36a:	0905                	add	s2,s2,1
 36c:	fd679de3          	bne	a5,s6,346 <gets+0x22>
  for(i=0; i+1 < max; ){
 370:	89a6                	mv	s3,s1
 372:	a011                	j	376 <gets+0x52>
 374:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 376:	99de                	add	s3,s3,s7
 378:	00098023          	sb	zero,0(s3)
  return buf;
}
 37c:	855e                	mv	a0,s7
 37e:	60e6                	ld	ra,88(sp)
 380:	6446                	ld	s0,80(sp)
 382:	64a6                	ld	s1,72(sp)
 384:	6906                	ld	s2,64(sp)
 386:	79e2                	ld	s3,56(sp)
 388:	7a42                	ld	s4,48(sp)
 38a:	7aa2                	ld	s5,40(sp)
 38c:	7b02                	ld	s6,32(sp)
 38e:	6be2                	ld	s7,24(sp)
 390:	6125                	add	sp,sp,96
 392:	8082                	ret

0000000000000394 <stat>:

int
stat(const char *n, struct stat *st)
{
 394:	1101                	add	sp,sp,-32
 396:	ec06                	sd	ra,24(sp)
 398:	e822                	sd	s0,16(sp)
 39a:	e426                	sd	s1,8(sp)
 39c:	e04a                	sd	s2,0(sp)
 39e:	1000                	add	s0,sp,32
 3a0:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 3a2:	4581                	li	a1,0
 3a4:	210000ef          	jal	5b4 <open>
  if(fd < 0)
 3a8:	02054163          	bltz	a0,3ca <stat+0x36>
 3ac:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 3ae:	85ca                	mv	a1,s2
 3b0:	21c000ef          	jal	5cc <fstat>
 3b4:	892a                	mv	s2,a0
  close(fd);
 3b6:	8526                	mv	a0,s1
 3b8:	1e4000ef          	jal	59c <close>
  return r;
}
 3bc:	854a                	mv	a0,s2
 3be:	60e2                	ld	ra,24(sp)
 3c0:	6442                	ld	s0,16(sp)
 3c2:	64a2                	ld	s1,8(sp)
 3c4:	6902                	ld	s2,0(sp)
 3c6:	6105                	add	sp,sp,32
 3c8:	8082                	ret
    return -1;
 3ca:	597d                	li	s2,-1
 3cc:	bfc5                	j	3bc <stat+0x28>

00000000000003ce <atoi>:

int
atoi(const char *s)
{
 3ce:	1141                	add	sp,sp,-16
 3d0:	e422                	sd	s0,8(sp)
 3d2:	0800                	add	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 3d4:	00054683          	lbu	a3,0(a0)
 3d8:	fd06879b          	addw	a5,a3,-48
 3dc:	0ff7f793          	zext.b	a5,a5
 3e0:	4625                	li	a2,9
 3e2:	02f66863          	bltu	a2,a5,412 <atoi+0x44>
 3e6:	872a                	mv	a4,a0
  n = 0;
 3e8:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 3ea:	0705                	add	a4,a4,1
 3ec:	0025179b          	sllw	a5,a0,0x2
 3f0:	9fa9                	addw	a5,a5,a0
 3f2:	0017979b          	sllw	a5,a5,0x1
 3f6:	9fb5                	addw	a5,a5,a3
 3f8:	fd07851b          	addw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 3fc:	00074683          	lbu	a3,0(a4)
 400:	fd06879b          	addw	a5,a3,-48
 404:	0ff7f793          	zext.b	a5,a5
 408:	fef671e3          	bgeu	a2,a5,3ea <atoi+0x1c>
  return n;
}
 40c:	6422                	ld	s0,8(sp)
 40e:	0141                	add	sp,sp,16
 410:	8082                	ret
  n = 0;
 412:	4501                	li	a0,0
 414:	bfe5                	j	40c <atoi+0x3e>

0000000000000416 <itoa>:

char * itoa(int num) {
 416:	1141                	add	sp,sp,-16
 418:	e422                	sd	s0,8(sp)
 41a:	0800                	add	s0,sp,16
	int i = 0;           // index for string when adding digits
	int start, end;      // used to reverse the digits;
	int isneg = (num < 0); // integer (boolean) indicating num is negative
	char tmpchar;        // temp variable used to swap characters

	if (num == 0) { // zero is a special case
 41c:	cd35                	beqz	a0,498 <itoa+0x82>
 41e:	00001617          	auipc	a2,0x1
 422:	ff260613          	add	a2,a2,-14 # 1410 <str.0>
 426:	85b2                	mv	a1,a2
 428:	872a                	mv	a4,a0
	int i = 0;           // index for string when adding digits
 42a:	4781                	li	a5,0
		str[i] = '\0'; // NULL terminate string
		return str; // return with the string, "0"
	}     // None of the rest executes for zero

	while (num != 0) { // not zero, convert each digit
		str[i++] = (num % 10) + '0'; // add ASCII char in reverse order
 42c:	4829                	li	a6,10
 42e:	88be                	mv	a7,a5
 430:	2785                	addw	a5,a5,1
 432:	030766bb          	remw	a3,a4,a6
 436:	0306869b          	addw	a3,a3,48
 43a:	00d58023          	sb	a3,0(a1)
		num = num / 10; // go to next digit
 43e:	0307473b          	divw	a4,a4,a6
	while (num != 0) { // not zero, convert each digit
 442:	0585                	add	a1,a1,1
 444:	f76d                	bnez	a4,42e <itoa+0x18>
	}

	if (isneg) str[i++] = '-'; // if negative add the minus sign
 446:	06054463          	bltz	a0,4ae <itoa+0x98>
	str[i] = '\0'; // NULL terminate the string
 44a:	00001717          	auipc	a4,0x1
 44e:	fc670713          	add	a4,a4,-58 # 1410 <str.0>
 452:	973e                	add	a4,a4,a5
 454:	00070023          	sb	zero,0(a4)

	// now reverse the string
	start = 0; // initialize start and end to the first and last ASCII
	end = i - 1; // character positions (not the NULL)
 458:	fff7859b          	addw	a1,a5,-1
	while (start < end) { // swap the char at end with the one at start
 45c:	02b05763          	blez	a1,48a <itoa+0x74>
 460:	86ba                	mv	a3,a4
 462:	fff7871b          	addw	a4,a5,-1
		tmpchar = str[start];
 466:	00064783          	lbu	a5,0(a2)
		str[start] = str[end];
 46a:	fff6c503          	lbu	a0,-1(a3)
 46e:	00a60023          	sb	a0,0(a2)
		str[end] = tmpchar;
 472:	fef68fa3          	sb	a5,-1(a3)
		start++;
		end--;
 476:	fff5879b          	addw	a5,a1,-1
 47a:	0007859b          	sext.w	a1,a5
	while (start < end) { // swap the char at end with the one at start
 47e:	0605                	add	a2,a2,1
 480:	16fd                	add	a3,a3,-1
 482:	40f707bb          	subw	a5,a4,a5
 486:	feb7c0e3          	blt	a5,a1,466 <itoa+0x50>
	}
	return str;
}
 48a:	00001517          	auipc	a0,0x1
 48e:	f8650513          	add	a0,a0,-122 # 1410 <str.0>
 492:	6422                	ld	s0,8(sp)
 494:	0141                	add	sp,sp,16
 496:	8082                	ret
		str[i++] = '0'; // set string to "0"
 498:	00001797          	auipc	a5,0x1
 49c:	f7878793          	add	a5,a5,-136 # 1410 <str.0>
 4a0:	03000713          	li	a4,48
 4a4:	00e78023          	sb	a4,0(a5)
		str[i] = '\0'; // NULL terminate string
 4a8:	000780a3          	sb	zero,1(a5)
		return str; // return with the string, "0"
 4ac:	bff9                	j	48a <itoa+0x74>
	if (isneg) str[i++] = '-'; // if negative add the minus sign
 4ae:	00001717          	auipc	a4,0x1
 4b2:	f6270713          	add	a4,a4,-158 # 1410 <str.0>
 4b6:	97ba                	add	a5,a5,a4
 4b8:	02d00713          	li	a4,45
 4bc:	00e78023          	sb	a4,0(a5)
 4c0:	0028879b          	addw	a5,a7,2
 4c4:	b759                	j	44a <itoa+0x34>

00000000000004c6 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 4c6:	1141                	add	sp,sp,-16
 4c8:	e422                	sd	s0,8(sp)
 4ca:	0800                	add	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 4cc:	02b57463          	bgeu	a0,a1,4f4 <memmove+0x2e>
    while(n-- > 0)
 4d0:	00c05f63          	blez	a2,4ee <memmove+0x28>
 4d4:	1602                	sll	a2,a2,0x20
 4d6:	9201                	srl	a2,a2,0x20
 4d8:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 4dc:	872a                	mv	a4,a0
      *dst++ = *src++;
 4de:	0585                	add	a1,a1,1
 4e0:	0705                	add	a4,a4,1
 4e2:	fff5c683          	lbu	a3,-1(a1)
 4e6:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 4ea:	fee79ae3          	bne	a5,a4,4de <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 4ee:	6422                	ld	s0,8(sp)
 4f0:	0141                	add	sp,sp,16
 4f2:	8082                	ret
    dst += n;
 4f4:	00c50733          	add	a4,a0,a2
    src += n;
 4f8:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 4fa:	fec05ae3          	blez	a2,4ee <memmove+0x28>
 4fe:	fff6079b          	addw	a5,a2,-1
 502:	1782                	sll	a5,a5,0x20
 504:	9381                	srl	a5,a5,0x20
 506:	fff7c793          	not	a5,a5
 50a:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 50c:	15fd                	add	a1,a1,-1
 50e:	177d                	add	a4,a4,-1
 510:	0005c683          	lbu	a3,0(a1)
 514:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 518:	fee79ae3          	bne	a5,a4,50c <memmove+0x46>
 51c:	bfc9                	j	4ee <memmove+0x28>

000000000000051e <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 51e:	1141                	add	sp,sp,-16
 520:	e422                	sd	s0,8(sp)
 522:	0800                	add	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 524:	ca05                	beqz	a2,554 <memcmp+0x36>
 526:	fff6069b          	addw	a3,a2,-1
 52a:	1682                	sll	a3,a3,0x20
 52c:	9281                	srl	a3,a3,0x20
 52e:	0685                	add	a3,a3,1
 530:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 532:	00054783          	lbu	a5,0(a0)
 536:	0005c703          	lbu	a4,0(a1)
 53a:	00e79863          	bne	a5,a4,54a <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 53e:	0505                	add	a0,a0,1
    p2++;
 540:	0585                	add	a1,a1,1
  while (n-- > 0) {
 542:	fed518e3          	bne	a0,a3,532 <memcmp+0x14>
  }
  return 0;
 546:	4501                	li	a0,0
 548:	a019                	j	54e <memcmp+0x30>
      return *p1 - *p2;
 54a:	40e7853b          	subw	a0,a5,a4
}
 54e:	6422                	ld	s0,8(sp)
 550:	0141                	add	sp,sp,16
 552:	8082                	ret
  return 0;
 554:	4501                	li	a0,0
 556:	bfe5                	j	54e <memcmp+0x30>

0000000000000558 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 558:	1141                	add	sp,sp,-16
 55a:	e406                	sd	ra,8(sp)
 55c:	e022                	sd	s0,0(sp)
 55e:	0800                	add	s0,sp,16
  return memmove(dst, src, n);
 560:	f67ff0ef          	jal	4c6 <memmove>
}
 564:	60a2                	ld	ra,8(sp)
 566:	6402                	ld	s0,0(sp)
 568:	0141                	add	sp,sp,16
 56a:	8082                	ret

000000000000056c <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 56c:	4885                	li	a7,1
 ecall
 56e:	00000073          	ecall
 ret
 572:	8082                	ret

0000000000000574 <exit>:
.global exit
exit:
 li a7, SYS_exit
 574:	4889                	li	a7,2
 ecall
 576:	00000073          	ecall
 ret
 57a:	8082                	ret

000000000000057c <wait>:
.global wait
wait:
 li a7, SYS_wait
 57c:	488d                	li	a7,3
 ecall
 57e:	00000073          	ecall
 ret
 582:	8082                	ret

0000000000000584 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 584:	4891                	li	a7,4
 ecall
 586:	00000073          	ecall
 ret
 58a:	8082                	ret

000000000000058c <read>:
.global read
read:
 li a7, SYS_read
 58c:	4895                	li	a7,5
 ecall
 58e:	00000073          	ecall
 ret
 592:	8082                	ret

0000000000000594 <write>:
.global write
write:
 li a7, SYS_write
 594:	48c1                	li	a7,16
 ecall
 596:	00000073          	ecall
 ret
 59a:	8082                	ret

000000000000059c <close>:
.global close
close:
 li a7, SYS_close
 59c:	48d5                	li	a7,21
 ecall
 59e:	00000073          	ecall
 ret
 5a2:	8082                	ret

00000000000005a4 <kill>:
.global kill
kill:
 li a7, SYS_kill
 5a4:	4899                	li	a7,6
 ecall
 5a6:	00000073          	ecall
 ret
 5aa:	8082                	ret

00000000000005ac <exec>:
.global exec
exec:
 li a7, SYS_exec
 5ac:	489d                	li	a7,7
 ecall
 5ae:	00000073          	ecall
 ret
 5b2:	8082                	ret

00000000000005b4 <open>:
.global open
open:
 li a7, SYS_open
 5b4:	48bd                	li	a7,15
 ecall
 5b6:	00000073          	ecall
 ret
 5ba:	8082                	ret

00000000000005bc <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 5bc:	48c5                	li	a7,17
 ecall
 5be:	00000073          	ecall
 ret
 5c2:	8082                	ret

00000000000005c4 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 5c4:	48c9                	li	a7,18
 ecall
 5c6:	00000073          	ecall
 ret
 5ca:	8082                	ret

00000000000005cc <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 5cc:	48a1                	li	a7,8
 ecall
 5ce:	00000073          	ecall
 ret
 5d2:	8082                	ret

00000000000005d4 <link>:
.global link
link:
 li a7, SYS_link
 5d4:	48cd                	li	a7,19
 ecall
 5d6:	00000073          	ecall
 ret
 5da:	8082                	ret

00000000000005dc <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 5dc:	48d1                	li	a7,20
 ecall
 5de:	00000073          	ecall
 ret
 5e2:	8082                	ret

00000000000005e4 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 5e4:	48a5                	li	a7,9
 ecall
 5e6:	00000073          	ecall
 ret
 5ea:	8082                	ret

00000000000005ec <dup>:
.global dup
dup:
 li a7, SYS_dup
 5ec:	48a9                	li	a7,10
 ecall
 5ee:	00000073          	ecall
 ret
 5f2:	8082                	ret

00000000000005f4 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 5f4:	48ad                	li	a7,11
 ecall
 5f6:	00000073          	ecall
 ret
 5fa:	8082                	ret

00000000000005fc <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
 5fc:	48b1                	li	a7,12
 ecall
 5fe:	00000073          	ecall
 ret
 602:	8082                	ret

0000000000000604 <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
 604:	48b5                	li	a7,13
 ecall
 606:	00000073          	ecall
 ret
 60a:	8082                	ret

000000000000060c <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 60c:	48b9                	li	a7,14
 ecall
 60e:	00000073          	ecall
 ret
 612:	8082                	ret

0000000000000614 <nice>:
.global nice
nice:
 li a7, SYS_nice
 614:	48d9                	li	a7,22
 ecall
 616:	00000073          	ecall
 ret
 61a:	8082                	ret

000000000000061c <getpri>:
.global getpri
getpri:
 li a7, SYS_getpri
 61c:	48dd                	li	a7,23
 ecall
 61e:	00000073          	ecall
 ret
 622:	8082                	ret

0000000000000624 <setpri>:
.global setpri
setpri:
 li a7, SYS_setpri
 624:	48e1                	li	a7,24
 ecall
 626:	00000073          	ecall
 ret
 62a:	8082                	ret

000000000000062c <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 62c:	1101                	add	sp,sp,-32
 62e:	ec06                	sd	ra,24(sp)
 630:	e822                	sd	s0,16(sp)
 632:	1000                	add	s0,sp,32
 634:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 638:	4605                	li	a2,1
 63a:	fef40593          	add	a1,s0,-17
 63e:	f57ff0ef          	jal	594 <write>
}
 642:	60e2                	ld	ra,24(sp)
 644:	6442                	ld	s0,16(sp)
 646:	6105                	add	sp,sp,32
 648:	8082                	ret

000000000000064a <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 64a:	7139                	add	sp,sp,-64
 64c:	fc06                	sd	ra,56(sp)
 64e:	f822                	sd	s0,48(sp)
 650:	f426                	sd	s1,40(sp)
 652:	f04a                	sd	s2,32(sp)
 654:	ec4e                	sd	s3,24(sp)
 656:	0080                	add	s0,sp,64
 658:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 65a:	c299                	beqz	a3,660 <printint+0x16>
 65c:	0805c763          	bltz	a1,6ea <printint+0xa0>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
 660:	2581                	sext.w	a1,a1
  neg = 0;
 662:	4881                	li	a7,0
 664:	fc040693          	add	a3,s0,-64
  }

  i = 0;
 668:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 66a:	2601                	sext.w	a2,a2
 66c:	00000517          	auipc	a0,0x0
 670:	51450513          	add	a0,a0,1300 # b80 <digits>
 674:	883a                	mv	a6,a4
 676:	2705                	addw	a4,a4,1
 678:	02c5f7bb          	remuw	a5,a1,a2
 67c:	1782                	sll	a5,a5,0x20
 67e:	9381                	srl	a5,a5,0x20
 680:	97aa                	add	a5,a5,a0
 682:	0007c783          	lbu	a5,0(a5)
 686:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 68a:	0005879b          	sext.w	a5,a1
 68e:	02c5d5bb          	divuw	a1,a1,a2
 692:	0685                	add	a3,a3,1
 694:	fec7f0e3          	bgeu	a5,a2,674 <printint+0x2a>
  if(neg)
 698:	00088c63          	beqz	a7,6b0 <printint+0x66>
    buf[i++] = '-';
 69c:	fd070793          	add	a5,a4,-48
 6a0:	00878733          	add	a4,a5,s0
 6a4:	02d00793          	li	a5,45
 6a8:	fef70823          	sb	a5,-16(a4)
 6ac:	0028071b          	addw	a4,a6,2

  while(--i >= 0)
 6b0:	02e05663          	blez	a4,6dc <printint+0x92>
 6b4:	fc040793          	add	a5,s0,-64
 6b8:	00e78933          	add	s2,a5,a4
 6bc:	fff78993          	add	s3,a5,-1
 6c0:	99ba                	add	s3,s3,a4
 6c2:	377d                	addw	a4,a4,-1
 6c4:	1702                	sll	a4,a4,0x20
 6c6:	9301                	srl	a4,a4,0x20
 6c8:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 6cc:	fff94583          	lbu	a1,-1(s2)
 6d0:	8526                	mv	a0,s1
 6d2:	f5bff0ef          	jal	62c <putc>
  while(--i >= 0)
 6d6:	197d                	add	s2,s2,-1
 6d8:	ff391ae3          	bne	s2,s3,6cc <printint+0x82>
}
 6dc:	70e2                	ld	ra,56(sp)
 6de:	7442                	ld	s0,48(sp)
 6e0:	74a2                	ld	s1,40(sp)
 6e2:	7902                	ld	s2,32(sp)
 6e4:	69e2                	ld	s3,24(sp)
 6e6:	6121                	add	sp,sp,64
 6e8:	8082                	ret
    x = -xx;
 6ea:	40b005bb          	negw	a1,a1
    neg = 1;
 6ee:	4885                	li	a7,1
    x = -xx;
 6f0:	bf95                	j	664 <printint+0x1a>

00000000000006f2 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 6f2:	711d                	add	sp,sp,-96
 6f4:	ec86                	sd	ra,88(sp)
 6f6:	e8a2                	sd	s0,80(sp)
 6f8:	e4a6                	sd	s1,72(sp)
 6fa:	e0ca                	sd	s2,64(sp)
 6fc:	fc4e                	sd	s3,56(sp)
 6fe:	f852                	sd	s4,48(sp)
 700:	f456                	sd	s5,40(sp)
 702:	f05a                	sd	s6,32(sp)
 704:	ec5e                	sd	s7,24(sp)
 706:	e862                	sd	s8,16(sp)
 708:	e466                	sd	s9,8(sp)
 70a:	e06a                	sd	s10,0(sp)
 70c:	1080                	add	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 70e:	0005c903          	lbu	s2,0(a1)
 712:	24090763          	beqz	s2,960 <vprintf+0x26e>
 716:	8b2a                	mv	s6,a0
 718:	8a2e                	mv	s4,a1
 71a:	8bb2                	mv	s7,a2
  state = 0;
 71c:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 71e:	4481                	li	s1,0
 720:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 722:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 726:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 72a:	06c00c93          	li	s9,108
 72e:	a005                	j	74e <vprintf+0x5c>
        putc(fd, c0);
 730:	85ca                	mv	a1,s2
 732:	855a                	mv	a0,s6
 734:	ef9ff0ef          	jal	62c <putc>
 738:	a019                	j	73e <vprintf+0x4c>
    } else if(state == '%'){
 73a:	03598263          	beq	s3,s5,75e <vprintf+0x6c>
  for(i = 0; fmt[i]; i++){
 73e:	2485                	addw	s1,s1,1
 740:	8726                	mv	a4,s1
 742:	009a07b3          	add	a5,s4,s1
 746:	0007c903          	lbu	s2,0(a5)
 74a:	20090b63          	beqz	s2,960 <vprintf+0x26e>
    c0 = fmt[i] & 0xff;
 74e:	0009079b          	sext.w	a5,s2
    if(state == 0){
 752:	fe0994e3          	bnez	s3,73a <vprintf+0x48>
      if(c0 == '%'){
 756:	fd579de3          	bne	a5,s5,730 <vprintf+0x3e>
        state = '%';
 75a:	89be                	mv	s3,a5
 75c:	b7cd                	j	73e <vprintf+0x4c>
      if(c0) c1 = fmt[i+1] & 0xff;
 75e:	c7c9                	beqz	a5,7e8 <vprintf+0xf6>
 760:	00ea06b3          	add	a3,s4,a4
 764:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 768:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 76a:	c681                	beqz	a3,772 <vprintf+0x80>
 76c:	9752                	add	a4,a4,s4
 76e:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 772:	03878f63          	beq	a5,s8,7b0 <vprintf+0xbe>
      } else if(c0 == 'l' && c1 == 'd'){
 776:	05978963          	beq	a5,s9,7c8 <vprintf+0xd6>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 77a:	07500713          	li	a4,117
 77e:	0ee78363          	beq	a5,a4,864 <vprintf+0x172>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 782:	07800713          	li	a4,120
 786:	12e78563          	beq	a5,a4,8b0 <vprintf+0x1be>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 78a:	07000713          	li	a4,112
 78e:	14e78a63          	beq	a5,a4,8e2 <vprintf+0x1f0>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 's'){
 792:	07300713          	li	a4,115
 796:	18e78863          	beq	a5,a4,926 <vprintf+0x234>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 79a:	02500713          	li	a4,37
 79e:	04e79563          	bne	a5,a4,7e8 <vprintf+0xf6>
        putc(fd, '%');
 7a2:	02500593          	li	a1,37
 7a6:	855a                	mv	a0,s6
 7a8:	e85ff0ef          	jal	62c <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c);
      }
#endif
      state = 0;
 7ac:	4981                	li	s3,0
 7ae:	bf41                	j	73e <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 1);
 7b0:	008b8913          	add	s2,s7,8
 7b4:	4685                	li	a3,1
 7b6:	4629                	li	a2,10
 7b8:	000ba583          	lw	a1,0(s7)
 7bc:	855a                	mv	a0,s6
 7be:	e8dff0ef          	jal	64a <printint>
 7c2:	8bca                	mv	s7,s2
      state = 0;
 7c4:	4981                	li	s3,0
 7c6:	bfa5                	j	73e <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'd'){
 7c8:	06400793          	li	a5,100
 7cc:	02f68963          	beq	a3,a5,7fe <vprintf+0x10c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 7d0:	06c00793          	li	a5,108
 7d4:	04f68263          	beq	a3,a5,818 <vprintf+0x126>
      } else if(c0 == 'l' && c1 == 'u'){
 7d8:	07500793          	li	a5,117
 7dc:	0af68063          	beq	a3,a5,87c <vprintf+0x18a>
      } else if(c0 == 'l' && c1 == 'x'){
 7e0:	07800793          	li	a5,120
 7e4:	0ef68263          	beq	a3,a5,8c8 <vprintf+0x1d6>
        putc(fd, '%');
 7e8:	02500593          	li	a1,37
 7ec:	855a                	mv	a0,s6
 7ee:	e3fff0ef          	jal	62c <putc>
        putc(fd, c0);
 7f2:	85ca                	mv	a1,s2
 7f4:	855a                	mv	a0,s6
 7f6:	e37ff0ef          	jal	62c <putc>
      state = 0;
 7fa:	4981                	li	s3,0
 7fc:	b789                	j	73e <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
 7fe:	008b8913          	add	s2,s7,8
 802:	4685                	li	a3,1
 804:	4629                	li	a2,10
 806:	000ba583          	lw	a1,0(s7)
 80a:	855a                	mv	a0,s6
 80c:	e3fff0ef          	jal	64a <printint>
        i += 1;
 810:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 812:	8bca                	mv	s7,s2
      state = 0;
 814:	4981                	li	s3,0
        i += 1;
 816:	b725                	j	73e <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 818:	06400793          	li	a5,100
 81c:	02f60763          	beq	a2,a5,84a <vprintf+0x158>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 820:	07500793          	li	a5,117
 824:	06f60963          	beq	a2,a5,896 <vprintf+0x1a4>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 828:	07800793          	li	a5,120
 82c:	faf61ee3          	bne	a2,a5,7e8 <vprintf+0xf6>
        printint(fd, va_arg(ap, uint64), 16, 0);
 830:	008b8913          	add	s2,s7,8
 834:	4681                	li	a3,0
 836:	4641                	li	a2,16
 838:	000ba583          	lw	a1,0(s7)
 83c:	855a                	mv	a0,s6
 83e:	e0dff0ef          	jal	64a <printint>
        i += 2;
 842:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 844:	8bca                	mv	s7,s2
      state = 0;
 846:	4981                	li	s3,0
        i += 2;
 848:	bddd                	j	73e <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
 84a:	008b8913          	add	s2,s7,8
 84e:	4685                	li	a3,1
 850:	4629                	li	a2,10
 852:	000ba583          	lw	a1,0(s7)
 856:	855a                	mv	a0,s6
 858:	df3ff0ef          	jal	64a <printint>
        i += 2;
 85c:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 85e:	8bca                	mv	s7,s2
      state = 0;
 860:	4981                	li	s3,0
        i += 2;
 862:	bdf1                	j	73e <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 0);
 864:	008b8913          	add	s2,s7,8
 868:	4681                	li	a3,0
 86a:	4629                	li	a2,10
 86c:	000ba583          	lw	a1,0(s7)
 870:	855a                	mv	a0,s6
 872:	dd9ff0ef          	jal	64a <printint>
 876:	8bca                	mv	s7,s2
      state = 0;
 878:	4981                	li	s3,0
 87a:	b5d1                	j	73e <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
 87c:	008b8913          	add	s2,s7,8
 880:	4681                	li	a3,0
 882:	4629                	li	a2,10
 884:	000ba583          	lw	a1,0(s7)
 888:	855a                	mv	a0,s6
 88a:	dc1ff0ef          	jal	64a <printint>
        i += 1;
 88e:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 890:	8bca                	mv	s7,s2
      state = 0;
 892:	4981                	li	s3,0
        i += 1;
 894:	b56d                	j	73e <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
 896:	008b8913          	add	s2,s7,8
 89a:	4681                	li	a3,0
 89c:	4629                	li	a2,10
 89e:	000ba583          	lw	a1,0(s7)
 8a2:	855a                	mv	a0,s6
 8a4:	da7ff0ef          	jal	64a <printint>
        i += 2;
 8a8:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 8aa:	8bca                	mv	s7,s2
      state = 0;
 8ac:	4981                	li	s3,0
        i += 2;
 8ae:	bd41                	j	73e <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 16, 0);
 8b0:	008b8913          	add	s2,s7,8
 8b4:	4681                	li	a3,0
 8b6:	4641                	li	a2,16
 8b8:	000ba583          	lw	a1,0(s7)
 8bc:	855a                	mv	a0,s6
 8be:	d8dff0ef          	jal	64a <printint>
 8c2:	8bca                	mv	s7,s2
      state = 0;
 8c4:	4981                	li	s3,0
 8c6:	bda5                	j	73e <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 16, 0);
 8c8:	008b8913          	add	s2,s7,8
 8cc:	4681                	li	a3,0
 8ce:	4641                	li	a2,16
 8d0:	000ba583          	lw	a1,0(s7)
 8d4:	855a                	mv	a0,s6
 8d6:	d75ff0ef          	jal	64a <printint>
        i += 1;
 8da:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 8dc:	8bca                	mv	s7,s2
      state = 0;
 8de:	4981                	li	s3,0
        i += 1;
 8e0:	bdb9                	j	73e <vprintf+0x4c>
        printptr(fd, va_arg(ap, uint64));
 8e2:	008b8d13          	add	s10,s7,8
 8e6:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 8ea:	03000593          	li	a1,48
 8ee:	855a                	mv	a0,s6
 8f0:	d3dff0ef          	jal	62c <putc>
  putc(fd, 'x');
 8f4:	07800593          	li	a1,120
 8f8:	855a                	mv	a0,s6
 8fa:	d33ff0ef          	jal	62c <putc>
 8fe:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 900:	00000b97          	auipc	s7,0x0
 904:	280b8b93          	add	s7,s7,640 # b80 <digits>
 908:	03c9d793          	srl	a5,s3,0x3c
 90c:	97de                	add	a5,a5,s7
 90e:	0007c583          	lbu	a1,0(a5)
 912:	855a                	mv	a0,s6
 914:	d19ff0ef          	jal	62c <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 918:	0992                	sll	s3,s3,0x4
 91a:	397d                	addw	s2,s2,-1
 91c:	fe0916e3          	bnez	s2,908 <vprintf+0x216>
        printptr(fd, va_arg(ap, uint64));
 920:	8bea                	mv	s7,s10
      state = 0;
 922:	4981                	li	s3,0
 924:	bd29                	j	73e <vprintf+0x4c>
        if((s = va_arg(ap, char*)) == 0)
 926:	008b8993          	add	s3,s7,8
 92a:	000bb903          	ld	s2,0(s7)
 92e:	00090f63          	beqz	s2,94c <vprintf+0x25a>
        for(; *s; s++)
 932:	00094583          	lbu	a1,0(s2)
 936:	c195                	beqz	a1,95a <vprintf+0x268>
          putc(fd, *s);
 938:	855a                	mv	a0,s6
 93a:	cf3ff0ef          	jal	62c <putc>
        for(; *s; s++)
 93e:	0905                	add	s2,s2,1
 940:	00094583          	lbu	a1,0(s2)
 944:	f9f5                	bnez	a1,938 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 946:	8bce                	mv	s7,s3
      state = 0;
 948:	4981                	li	s3,0
 94a:	bbd5                	j	73e <vprintf+0x4c>
          s = "(null)";
 94c:	00000917          	auipc	s2,0x0
 950:	22c90913          	add	s2,s2,556 # b78 <malloc+0x11e>
        for(; *s; s++)
 954:	02800593          	li	a1,40
 958:	b7c5                	j	938 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 95a:	8bce                	mv	s7,s3
      state = 0;
 95c:	4981                	li	s3,0
 95e:	b3c5                	j	73e <vprintf+0x4c>
    }
  }
}
 960:	60e6                	ld	ra,88(sp)
 962:	6446                	ld	s0,80(sp)
 964:	64a6                	ld	s1,72(sp)
 966:	6906                	ld	s2,64(sp)
 968:	79e2                	ld	s3,56(sp)
 96a:	7a42                	ld	s4,48(sp)
 96c:	7aa2                	ld	s5,40(sp)
 96e:	7b02                	ld	s6,32(sp)
 970:	6be2                	ld	s7,24(sp)
 972:	6c42                	ld	s8,16(sp)
 974:	6ca2                	ld	s9,8(sp)
 976:	6d02                	ld	s10,0(sp)
 978:	6125                	add	sp,sp,96
 97a:	8082                	ret

000000000000097c <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 97c:	715d                	add	sp,sp,-80
 97e:	ec06                	sd	ra,24(sp)
 980:	e822                	sd	s0,16(sp)
 982:	1000                	add	s0,sp,32
 984:	e010                	sd	a2,0(s0)
 986:	e414                	sd	a3,8(s0)
 988:	e818                	sd	a4,16(s0)
 98a:	ec1c                	sd	a5,24(s0)
 98c:	03043023          	sd	a6,32(s0)
 990:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 994:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 998:	8622                	mv	a2,s0
 99a:	d59ff0ef          	jal	6f2 <vprintf>
}
 99e:	60e2                	ld	ra,24(sp)
 9a0:	6442                	ld	s0,16(sp)
 9a2:	6161                	add	sp,sp,80
 9a4:	8082                	ret

00000000000009a6 <printf>:

void
printf(const char *fmt, ...)
{
 9a6:	711d                	add	sp,sp,-96
 9a8:	ec06                	sd	ra,24(sp)
 9aa:	e822                	sd	s0,16(sp)
 9ac:	1000                	add	s0,sp,32
 9ae:	e40c                	sd	a1,8(s0)
 9b0:	e810                	sd	a2,16(s0)
 9b2:	ec14                	sd	a3,24(s0)
 9b4:	f018                	sd	a4,32(s0)
 9b6:	f41c                	sd	a5,40(s0)
 9b8:	03043823          	sd	a6,48(s0)
 9bc:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 9c0:	00840613          	add	a2,s0,8
 9c4:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 9c8:	85aa                	mv	a1,a0
 9ca:	4505                	li	a0,1
 9cc:	d27ff0ef          	jal	6f2 <vprintf>
}
 9d0:	60e2                	ld	ra,24(sp)
 9d2:	6442                	ld	s0,16(sp)
 9d4:	6125                	add	sp,sp,96
 9d6:	8082                	ret

00000000000009d8 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 9d8:	1141                	add	sp,sp,-16
 9da:	e422                	sd	s0,8(sp)
 9dc:	0800                	add	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 9de:	ff050693          	add	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9e2:	00000797          	auipc	a5,0x0
 9e6:	61e7b783          	ld	a5,1566(a5) # 1000 <freep>
 9ea:	a02d                	j	a14 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 9ec:	4618                	lw	a4,8(a2)
 9ee:	9f2d                	addw	a4,a4,a1
 9f0:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 9f4:	6398                	ld	a4,0(a5)
 9f6:	6310                	ld	a2,0(a4)
 9f8:	a83d                	j	a36 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 9fa:	ff852703          	lw	a4,-8(a0)
 9fe:	9f31                	addw	a4,a4,a2
 a00:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 a02:	ff053683          	ld	a3,-16(a0)
 a06:	a091                	j	a4a <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a08:	6398                	ld	a4,0(a5)
 a0a:	00e7e463          	bltu	a5,a4,a12 <free+0x3a>
 a0e:	00e6ea63          	bltu	a3,a4,a22 <free+0x4a>
{
 a12:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a14:	fed7fae3          	bgeu	a5,a3,a08 <free+0x30>
 a18:	6398                	ld	a4,0(a5)
 a1a:	00e6e463          	bltu	a3,a4,a22 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a1e:	fee7eae3          	bltu	a5,a4,a12 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 a22:	ff852583          	lw	a1,-8(a0)
 a26:	6390                	ld	a2,0(a5)
 a28:	02059813          	sll	a6,a1,0x20
 a2c:	01c85713          	srl	a4,a6,0x1c
 a30:	9736                	add	a4,a4,a3
 a32:	fae60de3          	beq	a2,a4,9ec <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 a36:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 a3a:	4790                	lw	a2,8(a5)
 a3c:	02061593          	sll	a1,a2,0x20
 a40:	01c5d713          	srl	a4,a1,0x1c
 a44:	973e                	add	a4,a4,a5
 a46:	fae68ae3          	beq	a3,a4,9fa <free+0x22>
    p->s.ptr = bp->s.ptr;
 a4a:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 a4c:	00000717          	auipc	a4,0x0
 a50:	5af73a23          	sd	a5,1460(a4) # 1000 <freep>
}
 a54:	6422                	ld	s0,8(sp)
 a56:	0141                	add	sp,sp,16
 a58:	8082                	ret

0000000000000a5a <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 a5a:	7139                	add	sp,sp,-64
 a5c:	fc06                	sd	ra,56(sp)
 a5e:	f822                	sd	s0,48(sp)
 a60:	f426                	sd	s1,40(sp)
 a62:	f04a                	sd	s2,32(sp)
 a64:	ec4e                	sd	s3,24(sp)
 a66:	e852                	sd	s4,16(sp)
 a68:	e456                	sd	s5,8(sp)
 a6a:	e05a                	sd	s6,0(sp)
 a6c:	0080                	add	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 a6e:	02051493          	sll	s1,a0,0x20
 a72:	9081                	srl	s1,s1,0x20
 a74:	04bd                	add	s1,s1,15
 a76:	8091                	srl	s1,s1,0x4
 a78:	0014899b          	addw	s3,s1,1
 a7c:	0485                	add	s1,s1,1
  if((prevp = freep) == 0){
 a7e:	00000517          	auipc	a0,0x0
 a82:	58253503          	ld	a0,1410(a0) # 1000 <freep>
 a86:	c515                	beqz	a0,ab2 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a88:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a8a:	4798                	lw	a4,8(a5)
 a8c:	02977f63          	bgeu	a4,s1,aca <malloc+0x70>
  if(nu < 4096)
 a90:	8a4e                	mv	s4,s3
 a92:	0009871b          	sext.w	a4,s3
 a96:	6685                	lui	a3,0x1
 a98:	00d77363          	bgeu	a4,a3,a9e <malloc+0x44>
 a9c:	6a05                	lui	s4,0x1
 a9e:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 aa2:	004a1a1b          	sllw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 aa6:	00000917          	auipc	s2,0x0
 aaa:	55a90913          	add	s2,s2,1370 # 1000 <freep>
  if(p == (char*)-1)
 aae:	5afd                	li	s5,-1
 ab0:	a885                	j	b20 <malloc+0xc6>
    base.s.ptr = freep = prevp = &base;
 ab2:	00001797          	auipc	a5,0x1
 ab6:	97678793          	add	a5,a5,-1674 # 1428 <base>
 aba:	00000717          	auipc	a4,0x0
 abe:	54f73323          	sd	a5,1350(a4) # 1000 <freep>
 ac2:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 ac4:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 ac8:	b7e1                	j	a90 <malloc+0x36>
      if(p->s.size == nunits)
 aca:	02e48c63          	beq	s1,a4,b02 <malloc+0xa8>
        p->s.size -= nunits;
 ace:	4137073b          	subw	a4,a4,s3
 ad2:	c798                	sw	a4,8(a5)
        p += p->s.size;
 ad4:	02071693          	sll	a3,a4,0x20
 ad8:	01c6d713          	srl	a4,a3,0x1c
 adc:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 ade:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 ae2:	00000717          	auipc	a4,0x0
 ae6:	50a73f23          	sd	a0,1310(a4) # 1000 <freep>
      return (void*)(p + 1);
 aea:	01078513          	add	a0,a5,16
      if((p = morecore(nunits)) == 0)
        return 0;
  }
}
 aee:	70e2                	ld	ra,56(sp)
 af0:	7442                	ld	s0,48(sp)
 af2:	74a2                	ld	s1,40(sp)
 af4:	7902                	ld	s2,32(sp)
 af6:	69e2                	ld	s3,24(sp)
 af8:	6a42                	ld	s4,16(sp)
 afa:	6aa2                	ld	s5,8(sp)
 afc:	6b02                	ld	s6,0(sp)
 afe:	6121                	add	sp,sp,64
 b00:	8082                	ret
        prevp->s.ptr = p->s.ptr;
 b02:	6398                	ld	a4,0(a5)
 b04:	e118                	sd	a4,0(a0)
 b06:	bff1                	j	ae2 <malloc+0x88>
  hp->s.size = nu;
 b08:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 b0c:	0541                	add	a0,a0,16
 b0e:	ecbff0ef          	jal	9d8 <free>
  return freep;
 b12:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 b16:	dd61                	beqz	a0,aee <malloc+0x94>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 b18:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 b1a:	4798                	lw	a4,8(a5)
 b1c:	fa9777e3          	bgeu	a4,s1,aca <malloc+0x70>
    if(p == freep)
 b20:	00093703          	ld	a4,0(s2)
 b24:	853e                	mv	a0,a5
 b26:	fef719e3          	bne	a4,a5,b18 <malloc+0xbe>
  p = sbrk(nu * sizeof(Header));
 b2a:	8552                	mv	a0,s4
 b2c:	ad1ff0ef          	jal	5fc <sbrk>
  if(p == (char*)-1)
 b30:	fd551ce3          	bne	a0,s5,b08 <malloc+0xae>
        return 0;
 b34:	4501                	li	a0,0
 b36:	bf65                	j	aee <malloc+0x94>
