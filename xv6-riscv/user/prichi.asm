
user/_prichi:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <acquire_console_lock>:
// Function prototypes
void itoa_custom(int n, char *s);
void strcat_custom(char *dest, const char *src);

// Console lock functions using mkdir and unlink
void acquire_console_lock() {
   0:	1101                	add	sp,sp,-32
   2:	ec06                	sd	ra,24(sp)
   4:	e822                	sd	s0,16(sp)
   6:	e426                	sd	s1,8(sp)
   8:	1000                	add	s0,sp,32
    while (mkdir("console.lock") < 0) {
   a:	00001497          	auipc	s1,0x1
   e:	b3648493          	add	s1,s1,-1226 # b40 <malloc+0xde>
  12:	a021                	j	1a <acquire_console_lock+0x1a>
        // Wait and retry
        sleep(1);
  14:	4505                	li	a0,1
  16:	5f6000ef          	jal	60c <sleep>
    while (mkdir("console.lock") < 0) {
  1a:	8526                	mv	a0,s1
  1c:	5c8000ef          	jal	5e4 <mkdir>
  20:	fe054ae3          	bltz	a0,14 <acquire_console_lock+0x14>
    }
}
  24:	60e2                	ld	ra,24(sp)
  26:	6442                	ld	s0,16(sp)
  28:	64a2                	ld	s1,8(sp)
  2a:	6105                	add	sp,sp,32
  2c:	8082                	ret

000000000000002e <release_console_lock>:

void release_console_lock() {
  2e:	1141                	add	sp,sp,-16
  30:	e406                	sd	ra,8(sp)
  32:	e022                	sd	s0,0(sp)
  34:	0800                	add	s0,sp,16
    unlink("console.lock");
  36:	00001517          	auipc	a0,0x1
  3a:	b0a50513          	add	a0,a0,-1270 # b40 <malloc+0xde>
  3e:	58e000ef          	jal	5cc <unlink>
}
  42:	60a2                	ld	ra,8(sp)
  44:	6402                	ld	s0,0(sp)
  46:	0141                	add	sp,sp,16
  48:	8082                	ret

000000000000004a <itoa_custom>:

    exit(0);  // Exit successfully
}

// Function to convert an integer to a string (itoa_custom)
void itoa_custom(int n, char *s) {
  4a:	1141                	add	sp,sp,-16
  4c:	e422                	sd	s0,8(sp)
  4e:	0800                	add	s0,sp,16
    int i = 0;
    int is_negative = 0;

    if (n == 0) {
  50:	e901                	bnez	a0,60 <itoa_custom+0x16>
        s[i++] = '0';
  52:	03000793          	li	a5,48
  56:	00f58023          	sb	a5,0(a1)
        }
        if (is_negative) {
            s[i++] = '-';
        }
    }
    s[i] = '\0';
  5a:	000580a3          	sb	zero,1(a1)

    // Reverse the string
    int start = 0;
    int end = i - 1;
    char temp;
    while (start < end) {
  5e:	a895                	j	d2 <itoa_custom+0x88>
        if (n < 0) {
  60:	06054c63          	bltz	a0,d8 <itoa_custom+0x8e>
    int is_negative = 0;
  64:	4881                	li	a7,0
        while (n > 0) {
  66:	08a05563          	blez	a0,f0 <itoa_custom+0xa6>
            is_negative = 1;
  6a:	87ae                	mv	a5,a1
            s[i++] = n % 10 + '0';
  6c:	46a9                	li	a3,10
        while (n > 0) {
  6e:	4825                	li	a6,9
            s[i++] = n % 10 + '0';
  70:	02d5673b          	remw	a4,a0,a3
  74:	0307071b          	addw	a4,a4,48
  78:	00e78023          	sb	a4,0(a5)
            n /= 10;
  7c:	872a                	mv	a4,a0
  7e:	02d5453b          	divw	a0,a0,a3
        while (n > 0) {
  82:	863e                	mv	a2,a5
  84:	0785                	add	a5,a5,1
  86:	fee845e3          	blt	a6,a4,70 <itoa_custom+0x26>
            s[i++] = n % 10 + '0';
  8a:	9e0d                	subw	a2,a2,a1
  8c:	2605                	addw	a2,a2,1
  8e:	0006051b          	sext.w	a0,a2
        if (is_negative) {
  92:	04089763          	bnez	a7,e0 <itoa_custom+0x96>
    s[i] = '\0';
  96:	00a587b3          	add	a5,a1,a0
  9a:	00078023          	sb	zero,0(a5)
    int end = i - 1;
  9e:	fff5079b          	addw	a5,a0,-1
    while (start < end) {
  a2:	02f05863          	blez	a5,d2 <itoa_custom+0x88>
  a6:	872e                	mv	a4,a1
  a8:	95be                	add	a1,a1,a5
    int start = 0;
  aa:	4681                	li	a3,0
    while (start < end) {
  ac:	357d                	addw	a0,a0,-1
        temp = s[start];
  ae:	00074783          	lbu	a5,0(a4)
        s[start] = s[end];
  b2:	0005c603          	lbu	a2,0(a1)
  b6:	00c70023          	sb	a2,0(a4)
        s[end] = temp;
  ba:	00f58023          	sb	a5,0(a1)
        start++;
  be:	0016879b          	addw	a5,a3,1
  c2:	0007869b          	sext.w	a3,a5
    while (start < end) {
  c6:	0705                	add	a4,a4,1
  c8:	15fd                	add	a1,a1,-1
  ca:	40f507bb          	subw	a5,a0,a5
  ce:	fef6c0e3          	blt	a3,a5,ae <itoa_custom+0x64>
        end--;
    }
}
  d2:	6422                	ld	s0,8(sp)
  d4:	0141                	add	sp,sp,16
  d6:	8082                	ret
            n = -n;
  d8:	40a0053b          	negw	a0,a0
            is_negative = 1;
  dc:	4885                	li	a7,1
  de:	b771                	j	6a <itoa_custom+0x20>
            s[i++] = '-';
  e0:	952e                	add	a0,a0,a1
  e2:	02d00793          	li	a5,45
  e6:	00f50023          	sb	a5,0(a0)
  ea:	0016051b          	addw	a0,a2,1
  ee:	b765                	j	96 <itoa_custom+0x4c>
    s[i] = '\0';
  f0:	00058023          	sb	zero,0(a1)
    while (start < end) {
  f4:	bff9                	j	d2 <itoa_custom+0x88>

00000000000000f6 <strcat_custom>:

// Function to concatenate two strings (strcat_custom)
void strcat_custom(char *dest, const char *src) {
  f6:	1141                	add	sp,sp,-16
  f8:	e422                	sd	s0,8(sp)
  fa:	0800                	add	s0,sp,16
    // Find the end of dest
    while (*dest) dest++;
  fc:	00054783          	lbu	a5,0(a0)
 100:	c789                	beqz	a5,10a <strcat_custom+0x14>
 102:	0505                	add	a0,a0,1
 104:	00054783          	lbu	a5,0(a0)
 108:	ffed                	bnez	a5,102 <strcat_custom+0xc>
    // Copy src to dest
    while ((*dest++ = *src++));
 10a:	0585                	add	a1,a1,1
 10c:	0505                	add	a0,a0,1
 10e:	fff5c783          	lbu	a5,-1(a1)
 112:	fef50fa3          	sb	a5,-1(a0)
 116:	fbf5                	bnez	a5,10a <strcat_custom+0x14>
}
 118:	6422                	ld	s0,8(sp)
 11a:	0141                	add	sp,sp,16
 11c:	8082                	ret

000000000000011e <main>:
{
 11e:	7115                	add	sp,sp,-224
 120:	ed86                	sd	ra,216(sp)
 122:	e9a2                	sd	s0,208(sp)
 124:	e5a6                	sd	s1,200(sp)
 126:	e1ca                	sd	s2,192(sp)
 128:	fd4e                	sd	s3,184(sp)
 12a:	f952                	sd	s4,176(sp)
 12c:	f556                	sd	s5,168(sp)
 12e:	f15a                	sd	s6,160(sp)
 130:	1180                	add	s0,sp,224
    if (argc < 2) {  // No number to count to; print an error
 132:	4785                	li	a5,1
 134:	0ea7dc63          	bge	a5,a0,22c <main+0x10e>
 138:	84ae                	mv	s1,a1
    } else if (argc > 2) { // Optional child number is provided
 13a:	4789                	li	a5,2
 13c:	10a7d163          	bge	a5,a0,23e <main+0x120>
        childid = atoi(argv[2]); // Convert the string to int
 140:	6988                	ld	a0,16(a1)
 142:	294000ef          	jal	3d6 <atoi>
 146:	892a                	mv	s2,a0
    count = atoi(argv[1]);   // Get the number to count to as an integer
 148:	6488                	ld	a0,8(s1)
 14a:	28c000ef          	jal	3d6 <atoi>
 14e:	89aa                	mv	s3,a0
    if (setpri(priority) < 0) {
 150:	4515                	li	a0,5
 152:	02a9653b          	remw	a0,s2,a0
 156:	4d6000ef          	jal	62c <setpri>
 15a:	0e054663          	bltz	a0,246 <main+0x128>
        acquire_console_lock();
 15e:	ea3ff0ef          	jal	0 <acquire_console_lock>
        printf("Child %d set to priority %d\n", childid, getpri());
 162:	4c2000ef          	jal	624 <getpri>
 166:	862a                	mv	a2,a0
 168:	85ca                	mv	a1,s2
 16a:	00001517          	auipc	a0,0x1
 16e:	a3e50513          	add	a0,a0,-1474 # ba8 <malloc+0x146>
 172:	03d000ef          	jal	9ae <printf>
        release_console_lock();
 176:	eb9ff0ef          	jal	2e <release_console_lock>
    acquire_console_lock();
 17a:	e87ff0ef          	jal	0 <acquire_console_lock>
    printf("Child %d is running with priority %d\n", childid, getpri());
 17e:	4a6000ef          	jal	624 <getpri>
 182:	862a                	mv	a2,a0
 184:	85ca                	mv	a1,s2
 186:	00001517          	auipc	a0,0x1
 18a:	a4250513          	add	a0,a0,-1470 # bc8 <malloc+0x166>
 18e:	021000ef          	jal	9ae <printf>
    release_console_lock();
 192:	e9dff0ef          	jal	2e <release_console_lock>
    for (i = 1; i <= count; i++) {
 196:	09305863          	blez	s3,226 <main+0x108>
 19a:	4485                	li	s1,1
        strcat_custom(buffer, "Child: ");
 19c:	00001b17          	auipc	s6,0x1
 1a0:	a54b0b13          	add	s6,s6,-1452 # bf0 <malloc+0x18e>
        strcat_custom(buffer, "\tCount: ");
 1a4:	00001a97          	auipc	s5,0x1
 1a8:	a54a8a93          	add	s5,s5,-1452 # bf8 <malloc+0x196>
        strcat_custom(buffer, "\n");
 1ac:	00001a17          	auipc	s4,0x1
 1b0:	a5ca0a13          	add	s4,s4,-1444 # c08 <malloc+0x1a6>
        itoa_custom(childid, childid_str);
 1b4:	f3040593          	add	a1,s0,-208
 1b8:	854a                	mv	a0,s2
 1ba:	e91ff0ef          	jal	4a <itoa_custom>
        itoa_custom(i, count_str);
 1be:	f2040593          	add	a1,s0,-224
 1c2:	8526                	mv	a0,s1
 1c4:	e87ff0ef          	jal	4a <itoa_custom>
        buffer[0] = '\0';  // Initialize buffer to empty string
 1c8:	f4040023          	sb	zero,-192(s0)
        strcat_custom(buffer, "Child: ");
 1cc:	85da                	mv	a1,s6
 1ce:	f4040513          	add	a0,s0,-192
 1d2:	f25ff0ef          	jal	f6 <strcat_custom>
        strcat_custom(buffer, childid_str);
 1d6:	f3040593          	add	a1,s0,-208
 1da:	f4040513          	add	a0,s0,-192
 1de:	f19ff0ef          	jal	f6 <strcat_custom>
        strcat_custom(buffer, "\tCount: ");
 1e2:	85d6                	mv	a1,s5
 1e4:	f4040513          	add	a0,s0,-192
 1e8:	f0fff0ef          	jal	f6 <strcat_custom>
        strcat_custom(buffer, count_str);
 1ec:	f2040593          	add	a1,s0,-224
 1f0:	f4040513          	add	a0,s0,-192
 1f4:	f03ff0ef          	jal	f6 <strcat_custom>
        strcat_custom(buffer, "\n");
 1f8:	85d2                	mv	a1,s4
 1fa:	f4040513          	add	a0,s0,-192
 1fe:	ef9ff0ef          	jal	f6 <strcat_custom>
        acquire_console_lock();
 202:	dffff0ef          	jal	0 <acquire_console_lock>
        write(fd, buffer, strlen(buffer));
 206:	f4040513          	add	a0,s0,-192
 20a:	0b2000ef          	jal	2bc <strlen>
 20e:	0005061b          	sext.w	a2,a0
 212:	f4040593          	add	a1,s0,-192
 216:	4505                	li	a0,1
 218:	384000ef          	jal	59c <write>
        release_console_lock();
 21c:	e13ff0ef          	jal	2e <release_console_lock>
    for (i = 1; i <= count; i++) {
 220:	2485                	addw	s1,s1,1
 222:	f899d9e3          	bge	s3,s1,1b4 <main+0x96>
    exit(0);  // Exit successfully
 226:	4501                	li	a0,0
 228:	354000ef          	jal	57c <exit>
        printf("Usage: prichi num_to_count_to [child_number]\n");
 22c:	00001517          	auipc	a0,0x1
 230:	92450513          	add	a0,a0,-1756 # b50 <malloc+0xee>
 234:	77a000ef          	jal	9ae <printf>
        exit(-1);    // Exit with error code
 238:	557d                	li	a0,-1
 23a:	342000ef          	jal	57c <exit>
        childid = getpid();  // Use process ID if no child number provided
 23e:	3be000ef          	jal	5fc <getpid>
 242:	892a                	mv	s2,a0
 244:	b711                	j	148 <main+0x2a>
        acquire_console_lock();
 246:	dbbff0ef          	jal	0 <acquire_console_lock>
        printf("Failed to set priority for child %d\n", childid);
 24a:	85ca                	mv	a1,s2
 24c:	00001517          	auipc	a0,0x1
 250:	93450513          	add	a0,a0,-1740 # b80 <malloc+0x11e>
 254:	75a000ef          	jal	9ae <printf>
        release_console_lock();
 258:	dd7ff0ef          	jal	2e <release_console_lock>
        exit(-1);
 25c:	557d                	li	a0,-1
 25e:	31e000ef          	jal	57c <exit>

0000000000000262 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start()
{
 262:	1141                	add	sp,sp,-16
 264:	e406                	sd	ra,8(sp)
 266:	e022                	sd	s0,0(sp)
 268:	0800                	add	s0,sp,16
  extern int main();
  main();
 26a:	eb5ff0ef          	jal	11e <main>
  exit(0);
 26e:	4501                	li	a0,0
 270:	30c000ef          	jal	57c <exit>

0000000000000274 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 274:	1141                	add	sp,sp,-16
 276:	e422                	sd	s0,8(sp)
 278:	0800                	add	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 27a:	87aa                	mv	a5,a0
 27c:	0585                	add	a1,a1,1
 27e:	0785                	add	a5,a5,1
 280:	fff5c703          	lbu	a4,-1(a1)
 284:	fee78fa3          	sb	a4,-1(a5)
 288:	fb75                	bnez	a4,27c <strcpy+0x8>
    ;
  return os;
}
 28a:	6422                	ld	s0,8(sp)
 28c:	0141                	add	sp,sp,16
 28e:	8082                	ret

0000000000000290 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 290:	1141                	add	sp,sp,-16
 292:	e422                	sd	s0,8(sp)
 294:	0800                	add	s0,sp,16
  while(*p && *p == *q)
 296:	00054783          	lbu	a5,0(a0)
 29a:	cb91                	beqz	a5,2ae <strcmp+0x1e>
 29c:	0005c703          	lbu	a4,0(a1)
 2a0:	00f71763          	bne	a4,a5,2ae <strcmp+0x1e>
    p++, q++;
 2a4:	0505                	add	a0,a0,1
 2a6:	0585                	add	a1,a1,1
  while(*p && *p == *q)
 2a8:	00054783          	lbu	a5,0(a0)
 2ac:	fbe5                	bnez	a5,29c <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 2ae:	0005c503          	lbu	a0,0(a1)
}
 2b2:	40a7853b          	subw	a0,a5,a0
 2b6:	6422                	ld	s0,8(sp)
 2b8:	0141                	add	sp,sp,16
 2ba:	8082                	ret

00000000000002bc <strlen>:

uint
strlen(const char *s)
{
 2bc:	1141                	add	sp,sp,-16
 2be:	e422                	sd	s0,8(sp)
 2c0:	0800                	add	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 2c2:	00054783          	lbu	a5,0(a0)
 2c6:	cf91                	beqz	a5,2e2 <strlen+0x26>
 2c8:	0505                	add	a0,a0,1
 2ca:	87aa                	mv	a5,a0
 2cc:	86be                	mv	a3,a5
 2ce:	0785                	add	a5,a5,1
 2d0:	fff7c703          	lbu	a4,-1(a5)
 2d4:	ff65                	bnez	a4,2cc <strlen+0x10>
 2d6:	40a6853b          	subw	a0,a3,a0
 2da:	2505                	addw	a0,a0,1
    ;
  return n;
}
 2dc:	6422                	ld	s0,8(sp)
 2de:	0141                	add	sp,sp,16
 2e0:	8082                	ret
  for(n = 0; s[n]; n++)
 2e2:	4501                	li	a0,0
 2e4:	bfe5                	j	2dc <strlen+0x20>

00000000000002e6 <memset>:

void*
memset(void *dst, int c, uint n)
{
 2e6:	1141                	add	sp,sp,-16
 2e8:	e422                	sd	s0,8(sp)
 2ea:	0800                	add	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 2ec:	ca19                	beqz	a2,302 <memset+0x1c>
 2ee:	87aa                	mv	a5,a0
 2f0:	1602                	sll	a2,a2,0x20
 2f2:	9201                	srl	a2,a2,0x20
 2f4:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 2f8:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 2fc:	0785                	add	a5,a5,1
 2fe:	fee79de3          	bne	a5,a4,2f8 <memset+0x12>
  }
  return dst;
}
 302:	6422                	ld	s0,8(sp)
 304:	0141                	add	sp,sp,16
 306:	8082                	ret

0000000000000308 <strchr>:

char*
strchr(const char *s, char c)
{
 308:	1141                	add	sp,sp,-16
 30a:	e422                	sd	s0,8(sp)
 30c:	0800                	add	s0,sp,16
  for(; *s; s++)
 30e:	00054783          	lbu	a5,0(a0)
 312:	cb99                	beqz	a5,328 <strchr+0x20>
    if(*s == c)
 314:	00f58763          	beq	a1,a5,322 <strchr+0x1a>
  for(; *s; s++)
 318:	0505                	add	a0,a0,1
 31a:	00054783          	lbu	a5,0(a0)
 31e:	fbfd                	bnez	a5,314 <strchr+0xc>
      return (char*)s;
  return 0;
 320:	4501                	li	a0,0
}
 322:	6422                	ld	s0,8(sp)
 324:	0141                	add	sp,sp,16
 326:	8082                	ret
  return 0;
 328:	4501                	li	a0,0
 32a:	bfe5                	j	322 <strchr+0x1a>

000000000000032c <gets>:

char*
gets(char *buf, int max)
{
 32c:	711d                	add	sp,sp,-96
 32e:	ec86                	sd	ra,88(sp)
 330:	e8a2                	sd	s0,80(sp)
 332:	e4a6                	sd	s1,72(sp)
 334:	e0ca                	sd	s2,64(sp)
 336:	fc4e                	sd	s3,56(sp)
 338:	f852                	sd	s4,48(sp)
 33a:	f456                	sd	s5,40(sp)
 33c:	f05a                	sd	s6,32(sp)
 33e:	ec5e                	sd	s7,24(sp)
 340:	1080                	add	s0,sp,96
 342:	8baa                	mv	s7,a0
 344:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 346:	892a                	mv	s2,a0
 348:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 34a:	4aa9                	li	s5,10
 34c:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 34e:	89a6                	mv	s3,s1
 350:	2485                	addw	s1,s1,1
 352:	0344d663          	bge	s1,s4,37e <gets+0x52>
    cc = read(0, &c, 1);
 356:	4605                	li	a2,1
 358:	faf40593          	add	a1,s0,-81
 35c:	4501                	li	a0,0
 35e:	236000ef          	jal	594 <read>
    if(cc < 1)
 362:	00a05e63          	blez	a0,37e <gets+0x52>
    buf[i++] = c;
 366:	faf44783          	lbu	a5,-81(s0)
 36a:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 36e:	01578763          	beq	a5,s5,37c <gets+0x50>
 372:	0905                	add	s2,s2,1
 374:	fd679de3          	bne	a5,s6,34e <gets+0x22>
  for(i=0; i+1 < max; ){
 378:	89a6                	mv	s3,s1
 37a:	a011                	j	37e <gets+0x52>
 37c:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 37e:	99de                	add	s3,s3,s7
 380:	00098023          	sb	zero,0(s3)
  return buf;
}
 384:	855e                	mv	a0,s7
 386:	60e6                	ld	ra,88(sp)
 388:	6446                	ld	s0,80(sp)
 38a:	64a6                	ld	s1,72(sp)
 38c:	6906                	ld	s2,64(sp)
 38e:	79e2                	ld	s3,56(sp)
 390:	7a42                	ld	s4,48(sp)
 392:	7aa2                	ld	s5,40(sp)
 394:	7b02                	ld	s6,32(sp)
 396:	6be2                	ld	s7,24(sp)
 398:	6125                	add	sp,sp,96
 39a:	8082                	ret

000000000000039c <stat>:

int
stat(const char *n, struct stat *st)
{
 39c:	1101                	add	sp,sp,-32
 39e:	ec06                	sd	ra,24(sp)
 3a0:	e822                	sd	s0,16(sp)
 3a2:	e426                	sd	s1,8(sp)
 3a4:	e04a                	sd	s2,0(sp)
 3a6:	1000                	add	s0,sp,32
 3a8:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 3aa:	4581                	li	a1,0
 3ac:	210000ef          	jal	5bc <open>
  if(fd < 0)
 3b0:	02054163          	bltz	a0,3d2 <stat+0x36>
 3b4:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 3b6:	85ca                	mv	a1,s2
 3b8:	21c000ef          	jal	5d4 <fstat>
 3bc:	892a                	mv	s2,a0
  close(fd);
 3be:	8526                	mv	a0,s1
 3c0:	1e4000ef          	jal	5a4 <close>
  return r;
}
 3c4:	854a                	mv	a0,s2
 3c6:	60e2                	ld	ra,24(sp)
 3c8:	6442                	ld	s0,16(sp)
 3ca:	64a2                	ld	s1,8(sp)
 3cc:	6902                	ld	s2,0(sp)
 3ce:	6105                	add	sp,sp,32
 3d0:	8082                	ret
    return -1;
 3d2:	597d                	li	s2,-1
 3d4:	bfc5                	j	3c4 <stat+0x28>

00000000000003d6 <atoi>:

int
atoi(const char *s)
{
 3d6:	1141                	add	sp,sp,-16
 3d8:	e422                	sd	s0,8(sp)
 3da:	0800                	add	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 3dc:	00054683          	lbu	a3,0(a0)
 3e0:	fd06879b          	addw	a5,a3,-48
 3e4:	0ff7f793          	zext.b	a5,a5
 3e8:	4625                	li	a2,9
 3ea:	02f66863          	bltu	a2,a5,41a <atoi+0x44>
 3ee:	872a                	mv	a4,a0
  n = 0;
 3f0:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 3f2:	0705                	add	a4,a4,1
 3f4:	0025179b          	sllw	a5,a0,0x2
 3f8:	9fa9                	addw	a5,a5,a0
 3fa:	0017979b          	sllw	a5,a5,0x1
 3fe:	9fb5                	addw	a5,a5,a3
 400:	fd07851b          	addw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 404:	00074683          	lbu	a3,0(a4)
 408:	fd06879b          	addw	a5,a3,-48
 40c:	0ff7f793          	zext.b	a5,a5
 410:	fef671e3          	bgeu	a2,a5,3f2 <atoi+0x1c>
  return n;
}
 414:	6422                	ld	s0,8(sp)
 416:	0141                	add	sp,sp,16
 418:	8082                	ret
  n = 0;
 41a:	4501                	li	a0,0
 41c:	bfe5                	j	414 <atoi+0x3e>

000000000000041e <itoa>:

char * itoa(int num) {
 41e:	1141                	add	sp,sp,-16
 420:	e422                	sd	s0,8(sp)
 422:	0800                	add	s0,sp,16
	int i = 0;           // index for string when adding digits
	int start, end;      // used to reverse the digits;
	int isneg = (num < 0); // integer (boolean) indicating num is negative
	char tmpchar;        // temp variable used to swap characters

	if (num == 0) { // zero is a special case
 424:	cd35                	beqz	a0,4a0 <itoa+0x82>
 426:	00001617          	auipc	a2,0x1
 42a:	bea60613          	add	a2,a2,-1046 # 1010 <str.0>
 42e:	85b2                	mv	a1,a2
 430:	872a                	mv	a4,a0
	int i = 0;           // index for string when adding digits
 432:	4781                	li	a5,0
		str[i] = '\0'; // NULL terminate string
		return str; // return with the string, "0"
	}     // None of the rest executes for zero

	while (num != 0) { // not zero, convert each digit
		str[i++] = (num % 10) + '0'; // add ASCII char in reverse order
 434:	4829                	li	a6,10
 436:	88be                	mv	a7,a5
 438:	2785                	addw	a5,a5,1
 43a:	030766bb          	remw	a3,a4,a6
 43e:	0306869b          	addw	a3,a3,48
 442:	00d58023          	sb	a3,0(a1)
		num = num / 10; // go to next digit
 446:	0307473b          	divw	a4,a4,a6
	while (num != 0) { // not zero, convert each digit
 44a:	0585                	add	a1,a1,1
 44c:	f76d                	bnez	a4,436 <itoa+0x18>
	}

	if (isneg) str[i++] = '-'; // if negative add the minus sign
 44e:	06054463          	bltz	a0,4b6 <itoa+0x98>
	str[i] = '\0'; // NULL terminate the string
 452:	00001717          	auipc	a4,0x1
 456:	bbe70713          	add	a4,a4,-1090 # 1010 <str.0>
 45a:	973e                	add	a4,a4,a5
 45c:	00070023          	sb	zero,0(a4)

	// now reverse the string
	start = 0; // initialize start and end to the first and last ASCII
	end = i - 1; // character positions (not the NULL)
 460:	fff7859b          	addw	a1,a5,-1
	while (start < end) { // swap the char at end with the one at start
 464:	02b05763          	blez	a1,492 <itoa+0x74>
 468:	86ba                	mv	a3,a4
 46a:	fff7871b          	addw	a4,a5,-1
		tmpchar = str[start];
 46e:	00064783          	lbu	a5,0(a2)
		str[start] = str[end];
 472:	fff6c503          	lbu	a0,-1(a3)
 476:	00a60023          	sb	a0,0(a2)
		str[end] = tmpchar;
 47a:	fef68fa3          	sb	a5,-1(a3)
		start++;
		end--;
 47e:	fff5879b          	addw	a5,a1,-1
 482:	0007859b          	sext.w	a1,a5
	while (start < end) { // swap the char at end with the one at start
 486:	0605                	add	a2,a2,1
 488:	16fd                	add	a3,a3,-1
 48a:	40f707bb          	subw	a5,a4,a5
 48e:	feb7c0e3          	blt	a5,a1,46e <itoa+0x50>
	}
	return str;
}
 492:	00001517          	auipc	a0,0x1
 496:	b7e50513          	add	a0,a0,-1154 # 1010 <str.0>
 49a:	6422                	ld	s0,8(sp)
 49c:	0141                	add	sp,sp,16
 49e:	8082                	ret
		str[i++] = '0'; // set string to "0"
 4a0:	00001797          	auipc	a5,0x1
 4a4:	b7078793          	add	a5,a5,-1168 # 1010 <str.0>
 4a8:	03000713          	li	a4,48
 4ac:	00e78023          	sb	a4,0(a5)
		str[i] = '\0'; // NULL terminate string
 4b0:	000780a3          	sb	zero,1(a5)
		return str; // return with the string, "0"
 4b4:	bff9                	j	492 <itoa+0x74>
	if (isneg) str[i++] = '-'; // if negative add the minus sign
 4b6:	00001717          	auipc	a4,0x1
 4ba:	b5a70713          	add	a4,a4,-1190 # 1010 <str.0>
 4be:	97ba                	add	a5,a5,a4
 4c0:	02d00713          	li	a4,45
 4c4:	00e78023          	sb	a4,0(a5)
 4c8:	0028879b          	addw	a5,a7,2
 4cc:	b759                	j	452 <itoa+0x34>

00000000000004ce <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 4ce:	1141                	add	sp,sp,-16
 4d0:	e422                	sd	s0,8(sp)
 4d2:	0800                	add	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 4d4:	02b57463          	bgeu	a0,a1,4fc <memmove+0x2e>
    while(n-- > 0)
 4d8:	00c05f63          	blez	a2,4f6 <memmove+0x28>
 4dc:	1602                	sll	a2,a2,0x20
 4de:	9201                	srl	a2,a2,0x20
 4e0:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 4e4:	872a                	mv	a4,a0
      *dst++ = *src++;
 4e6:	0585                	add	a1,a1,1
 4e8:	0705                	add	a4,a4,1
 4ea:	fff5c683          	lbu	a3,-1(a1)
 4ee:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 4f2:	fee79ae3          	bne	a5,a4,4e6 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 4f6:	6422                	ld	s0,8(sp)
 4f8:	0141                	add	sp,sp,16
 4fa:	8082                	ret
    dst += n;
 4fc:	00c50733          	add	a4,a0,a2
    src += n;
 500:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 502:	fec05ae3          	blez	a2,4f6 <memmove+0x28>
 506:	fff6079b          	addw	a5,a2,-1
 50a:	1782                	sll	a5,a5,0x20
 50c:	9381                	srl	a5,a5,0x20
 50e:	fff7c793          	not	a5,a5
 512:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 514:	15fd                	add	a1,a1,-1
 516:	177d                	add	a4,a4,-1
 518:	0005c683          	lbu	a3,0(a1)
 51c:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 520:	fee79ae3          	bne	a5,a4,514 <memmove+0x46>
 524:	bfc9                	j	4f6 <memmove+0x28>

0000000000000526 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 526:	1141                	add	sp,sp,-16
 528:	e422                	sd	s0,8(sp)
 52a:	0800                	add	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 52c:	ca05                	beqz	a2,55c <memcmp+0x36>
 52e:	fff6069b          	addw	a3,a2,-1
 532:	1682                	sll	a3,a3,0x20
 534:	9281                	srl	a3,a3,0x20
 536:	0685                	add	a3,a3,1
 538:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 53a:	00054783          	lbu	a5,0(a0)
 53e:	0005c703          	lbu	a4,0(a1)
 542:	00e79863          	bne	a5,a4,552 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 546:	0505                	add	a0,a0,1
    p2++;
 548:	0585                	add	a1,a1,1
  while (n-- > 0) {
 54a:	fed518e3          	bne	a0,a3,53a <memcmp+0x14>
  }
  return 0;
 54e:	4501                	li	a0,0
 550:	a019                	j	556 <memcmp+0x30>
      return *p1 - *p2;
 552:	40e7853b          	subw	a0,a5,a4
}
 556:	6422                	ld	s0,8(sp)
 558:	0141                	add	sp,sp,16
 55a:	8082                	ret
  return 0;
 55c:	4501                	li	a0,0
 55e:	bfe5                	j	556 <memcmp+0x30>

0000000000000560 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 560:	1141                	add	sp,sp,-16
 562:	e406                	sd	ra,8(sp)
 564:	e022                	sd	s0,0(sp)
 566:	0800                	add	s0,sp,16
  return memmove(dst, src, n);
 568:	f67ff0ef          	jal	4ce <memmove>
}
 56c:	60a2                	ld	ra,8(sp)
 56e:	6402                	ld	s0,0(sp)
 570:	0141                	add	sp,sp,16
 572:	8082                	ret

0000000000000574 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 574:	4885                	li	a7,1
 ecall
 576:	00000073          	ecall
 ret
 57a:	8082                	ret

000000000000057c <exit>:
.global exit
exit:
 li a7, SYS_exit
 57c:	4889                	li	a7,2
 ecall
 57e:	00000073          	ecall
 ret
 582:	8082                	ret

0000000000000584 <wait>:
.global wait
wait:
 li a7, SYS_wait
 584:	488d                	li	a7,3
 ecall
 586:	00000073          	ecall
 ret
 58a:	8082                	ret

000000000000058c <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 58c:	4891                	li	a7,4
 ecall
 58e:	00000073          	ecall
 ret
 592:	8082                	ret

0000000000000594 <read>:
.global read
read:
 li a7, SYS_read
 594:	4895                	li	a7,5
 ecall
 596:	00000073          	ecall
 ret
 59a:	8082                	ret

000000000000059c <write>:
.global write
write:
 li a7, SYS_write
 59c:	48c1                	li	a7,16
 ecall
 59e:	00000073          	ecall
 ret
 5a2:	8082                	ret

00000000000005a4 <close>:
.global close
close:
 li a7, SYS_close
 5a4:	48d5                	li	a7,21
 ecall
 5a6:	00000073          	ecall
 ret
 5aa:	8082                	ret

00000000000005ac <kill>:
.global kill
kill:
 li a7, SYS_kill
 5ac:	4899                	li	a7,6
 ecall
 5ae:	00000073          	ecall
 ret
 5b2:	8082                	ret

00000000000005b4 <exec>:
.global exec
exec:
 li a7, SYS_exec
 5b4:	489d                	li	a7,7
 ecall
 5b6:	00000073          	ecall
 ret
 5ba:	8082                	ret

00000000000005bc <open>:
.global open
open:
 li a7, SYS_open
 5bc:	48bd                	li	a7,15
 ecall
 5be:	00000073          	ecall
 ret
 5c2:	8082                	ret

00000000000005c4 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 5c4:	48c5                	li	a7,17
 ecall
 5c6:	00000073          	ecall
 ret
 5ca:	8082                	ret

00000000000005cc <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 5cc:	48c9                	li	a7,18
 ecall
 5ce:	00000073          	ecall
 ret
 5d2:	8082                	ret

00000000000005d4 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 5d4:	48a1                	li	a7,8
 ecall
 5d6:	00000073          	ecall
 ret
 5da:	8082                	ret

00000000000005dc <link>:
.global link
link:
 li a7, SYS_link
 5dc:	48cd                	li	a7,19
 ecall
 5de:	00000073          	ecall
 ret
 5e2:	8082                	ret

00000000000005e4 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 5e4:	48d1                	li	a7,20
 ecall
 5e6:	00000073          	ecall
 ret
 5ea:	8082                	ret

00000000000005ec <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 5ec:	48a5                	li	a7,9
 ecall
 5ee:	00000073          	ecall
 ret
 5f2:	8082                	ret

00000000000005f4 <dup>:
.global dup
dup:
 li a7, SYS_dup
 5f4:	48a9                	li	a7,10
 ecall
 5f6:	00000073          	ecall
 ret
 5fa:	8082                	ret

00000000000005fc <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 5fc:	48ad                	li	a7,11
 ecall
 5fe:	00000073          	ecall
 ret
 602:	8082                	ret

0000000000000604 <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
 604:	48b1                	li	a7,12
 ecall
 606:	00000073          	ecall
 ret
 60a:	8082                	ret

000000000000060c <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
 60c:	48b5                	li	a7,13
 ecall
 60e:	00000073          	ecall
 ret
 612:	8082                	ret

0000000000000614 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 614:	48b9                	li	a7,14
 ecall
 616:	00000073          	ecall
 ret
 61a:	8082                	ret

000000000000061c <nice>:
.global nice
nice:
 li a7, SYS_nice
 61c:	48d9                	li	a7,22
 ecall
 61e:	00000073          	ecall
 ret
 622:	8082                	ret

0000000000000624 <getpri>:
.global getpri
getpri:
 li a7, SYS_getpri
 624:	48dd                	li	a7,23
 ecall
 626:	00000073          	ecall
 ret
 62a:	8082                	ret

000000000000062c <setpri>:
.global setpri
setpri:
 li a7, SYS_setpri
 62c:	48e1                	li	a7,24
 ecall
 62e:	00000073          	ecall
 ret
 632:	8082                	ret

0000000000000634 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 634:	1101                	add	sp,sp,-32
 636:	ec06                	sd	ra,24(sp)
 638:	e822                	sd	s0,16(sp)
 63a:	1000                	add	s0,sp,32
 63c:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 640:	4605                	li	a2,1
 642:	fef40593          	add	a1,s0,-17
 646:	f57ff0ef          	jal	59c <write>
}
 64a:	60e2                	ld	ra,24(sp)
 64c:	6442                	ld	s0,16(sp)
 64e:	6105                	add	sp,sp,32
 650:	8082                	ret

0000000000000652 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 652:	7139                	add	sp,sp,-64
 654:	fc06                	sd	ra,56(sp)
 656:	f822                	sd	s0,48(sp)
 658:	f426                	sd	s1,40(sp)
 65a:	f04a                	sd	s2,32(sp)
 65c:	ec4e                	sd	s3,24(sp)
 65e:	0080                	add	s0,sp,64
 660:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 662:	c299                	beqz	a3,668 <printint+0x16>
 664:	0805c763          	bltz	a1,6f2 <printint+0xa0>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
 668:	2581                	sext.w	a1,a1
  neg = 0;
 66a:	4881                	li	a7,0
 66c:	fc040693          	add	a3,s0,-64
  }

  i = 0;
 670:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 672:	2601                	sext.w	a2,a2
 674:	00000517          	auipc	a0,0x0
 678:	5a450513          	add	a0,a0,1444 # c18 <digits>
 67c:	883a                	mv	a6,a4
 67e:	2705                	addw	a4,a4,1
 680:	02c5f7bb          	remuw	a5,a1,a2
 684:	1782                	sll	a5,a5,0x20
 686:	9381                	srl	a5,a5,0x20
 688:	97aa                	add	a5,a5,a0
 68a:	0007c783          	lbu	a5,0(a5)
 68e:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 692:	0005879b          	sext.w	a5,a1
 696:	02c5d5bb          	divuw	a1,a1,a2
 69a:	0685                	add	a3,a3,1
 69c:	fec7f0e3          	bgeu	a5,a2,67c <printint+0x2a>
  if(neg)
 6a0:	00088c63          	beqz	a7,6b8 <printint+0x66>
    buf[i++] = '-';
 6a4:	fd070793          	add	a5,a4,-48
 6a8:	00878733          	add	a4,a5,s0
 6ac:	02d00793          	li	a5,45
 6b0:	fef70823          	sb	a5,-16(a4)
 6b4:	0028071b          	addw	a4,a6,2

  while(--i >= 0)
 6b8:	02e05663          	blez	a4,6e4 <printint+0x92>
 6bc:	fc040793          	add	a5,s0,-64
 6c0:	00e78933          	add	s2,a5,a4
 6c4:	fff78993          	add	s3,a5,-1
 6c8:	99ba                	add	s3,s3,a4
 6ca:	377d                	addw	a4,a4,-1
 6cc:	1702                	sll	a4,a4,0x20
 6ce:	9301                	srl	a4,a4,0x20
 6d0:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 6d4:	fff94583          	lbu	a1,-1(s2)
 6d8:	8526                	mv	a0,s1
 6da:	f5bff0ef          	jal	634 <putc>
  while(--i >= 0)
 6de:	197d                	add	s2,s2,-1
 6e0:	ff391ae3          	bne	s2,s3,6d4 <printint+0x82>
}
 6e4:	70e2                	ld	ra,56(sp)
 6e6:	7442                	ld	s0,48(sp)
 6e8:	74a2                	ld	s1,40(sp)
 6ea:	7902                	ld	s2,32(sp)
 6ec:	69e2                	ld	s3,24(sp)
 6ee:	6121                	add	sp,sp,64
 6f0:	8082                	ret
    x = -xx;
 6f2:	40b005bb          	negw	a1,a1
    neg = 1;
 6f6:	4885                	li	a7,1
    x = -xx;
 6f8:	bf95                	j	66c <printint+0x1a>

00000000000006fa <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 6fa:	711d                	add	sp,sp,-96
 6fc:	ec86                	sd	ra,88(sp)
 6fe:	e8a2                	sd	s0,80(sp)
 700:	e4a6                	sd	s1,72(sp)
 702:	e0ca                	sd	s2,64(sp)
 704:	fc4e                	sd	s3,56(sp)
 706:	f852                	sd	s4,48(sp)
 708:	f456                	sd	s5,40(sp)
 70a:	f05a                	sd	s6,32(sp)
 70c:	ec5e                	sd	s7,24(sp)
 70e:	e862                	sd	s8,16(sp)
 710:	e466                	sd	s9,8(sp)
 712:	e06a                	sd	s10,0(sp)
 714:	1080                	add	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 716:	0005c903          	lbu	s2,0(a1)
 71a:	24090763          	beqz	s2,968 <vprintf+0x26e>
 71e:	8b2a                	mv	s6,a0
 720:	8a2e                	mv	s4,a1
 722:	8bb2                	mv	s7,a2
  state = 0;
 724:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 726:	4481                	li	s1,0
 728:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 72a:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 72e:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 732:	06c00c93          	li	s9,108
 736:	a005                	j	756 <vprintf+0x5c>
        putc(fd, c0);
 738:	85ca                	mv	a1,s2
 73a:	855a                	mv	a0,s6
 73c:	ef9ff0ef          	jal	634 <putc>
 740:	a019                	j	746 <vprintf+0x4c>
    } else if(state == '%'){
 742:	03598263          	beq	s3,s5,766 <vprintf+0x6c>
  for(i = 0; fmt[i]; i++){
 746:	2485                	addw	s1,s1,1
 748:	8726                	mv	a4,s1
 74a:	009a07b3          	add	a5,s4,s1
 74e:	0007c903          	lbu	s2,0(a5)
 752:	20090b63          	beqz	s2,968 <vprintf+0x26e>
    c0 = fmt[i] & 0xff;
 756:	0009079b          	sext.w	a5,s2
    if(state == 0){
 75a:	fe0994e3          	bnez	s3,742 <vprintf+0x48>
      if(c0 == '%'){
 75e:	fd579de3          	bne	a5,s5,738 <vprintf+0x3e>
        state = '%';
 762:	89be                	mv	s3,a5
 764:	b7cd                	j	746 <vprintf+0x4c>
      if(c0) c1 = fmt[i+1] & 0xff;
 766:	c7c9                	beqz	a5,7f0 <vprintf+0xf6>
 768:	00ea06b3          	add	a3,s4,a4
 76c:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 770:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 772:	c681                	beqz	a3,77a <vprintf+0x80>
 774:	9752                	add	a4,a4,s4
 776:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 77a:	03878f63          	beq	a5,s8,7b8 <vprintf+0xbe>
      } else if(c0 == 'l' && c1 == 'd'){
 77e:	05978963          	beq	a5,s9,7d0 <vprintf+0xd6>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 782:	07500713          	li	a4,117
 786:	0ee78363          	beq	a5,a4,86c <vprintf+0x172>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 78a:	07800713          	li	a4,120
 78e:	12e78563          	beq	a5,a4,8b8 <vprintf+0x1be>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 792:	07000713          	li	a4,112
 796:	14e78a63          	beq	a5,a4,8ea <vprintf+0x1f0>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 's'){
 79a:	07300713          	li	a4,115
 79e:	18e78863          	beq	a5,a4,92e <vprintf+0x234>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 7a2:	02500713          	li	a4,37
 7a6:	04e79563          	bne	a5,a4,7f0 <vprintf+0xf6>
        putc(fd, '%');
 7aa:	02500593          	li	a1,37
 7ae:	855a                	mv	a0,s6
 7b0:	e85ff0ef          	jal	634 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c);
      }
#endif
      state = 0;
 7b4:	4981                	li	s3,0
 7b6:	bf41                	j	746 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 1);
 7b8:	008b8913          	add	s2,s7,8
 7bc:	4685                	li	a3,1
 7be:	4629                	li	a2,10
 7c0:	000ba583          	lw	a1,0(s7)
 7c4:	855a                	mv	a0,s6
 7c6:	e8dff0ef          	jal	652 <printint>
 7ca:	8bca                	mv	s7,s2
      state = 0;
 7cc:	4981                	li	s3,0
 7ce:	bfa5                	j	746 <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'd'){
 7d0:	06400793          	li	a5,100
 7d4:	02f68963          	beq	a3,a5,806 <vprintf+0x10c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 7d8:	06c00793          	li	a5,108
 7dc:	04f68263          	beq	a3,a5,820 <vprintf+0x126>
      } else if(c0 == 'l' && c1 == 'u'){
 7e0:	07500793          	li	a5,117
 7e4:	0af68063          	beq	a3,a5,884 <vprintf+0x18a>
      } else if(c0 == 'l' && c1 == 'x'){
 7e8:	07800793          	li	a5,120
 7ec:	0ef68263          	beq	a3,a5,8d0 <vprintf+0x1d6>
        putc(fd, '%');
 7f0:	02500593          	li	a1,37
 7f4:	855a                	mv	a0,s6
 7f6:	e3fff0ef          	jal	634 <putc>
        putc(fd, c0);
 7fa:	85ca                	mv	a1,s2
 7fc:	855a                	mv	a0,s6
 7fe:	e37ff0ef          	jal	634 <putc>
      state = 0;
 802:	4981                	li	s3,0
 804:	b789                	j	746 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
 806:	008b8913          	add	s2,s7,8
 80a:	4685                	li	a3,1
 80c:	4629                	li	a2,10
 80e:	000ba583          	lw	a1,0(s7)
 812:	855a                	mv	a0,s6
 814:	e3fff0ef          	jal	652 <printint>
        i += 1;
 818:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 81a:	8bca                	mv	s7,s2
      state = 0;
 81c:	4981                	li	s3,0
        i += 1;
 81e:	b725                	j	746 <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 820:	06400793          	li	a5,100
 824:	02f60763          	beq	a2,a5,852 <vprintf+0x158>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 828:	07500793          	li	a5,117
 82c:	06f60963          	beq	a2,a5,89e <vprintf+0x1a4>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 830:	07800793          	li	a5,120
 834:	faf61ee3          	bne	a2,a5,7f0 <vprintf+0xf6>
        printint(fd, va_arg(ap, uint64), 16, 0);
 838:	008b8913          	add	s2,s7,8
 83c:	4681                	li	a3,0
 83e:	4641                	li	a2,16
 840:	000ba583          	lw	a1,0(s7)
 844:	855a                	mv	a0,s6
 846:	e0dff0ef          	jal	652 <printint>
        i += 2;
 84a:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 84c:	8bca                	mv	s7,s2
      state = 0;
 84e:	4981                	li	s3,0
        i += 2;
 850:	bddd                	j	746 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
 852:	008b8913          	add	s2,s7,8
 856:	4685                	li	a3,1
 858:	4629                	li	a2,10
 85a:	000ba583          	lw	a1,0(s7)
 85e:	855a                	mv	a0,s6
 860:	df3ff0ef          	jal	652 <printint>
        i += 2;
 864:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 866:	8bca                	mv	s7,s2
      state = 0;
 868:	4981                	li	s3,0
        i += 2;
 86a:	bdf1                	j	746 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 0);
 86c:	008b8913          	add	s2,s7,8
 870:	4681                	li	a3,0
 872:	4629                	li	a2,10
 874:	000ba583          	lw	a1,0(s7)
 878:	855a                	mv	a0,s6
 87a:	dd9ff0ef          	jal	652 <printint>
 87e:	8bca                	mv	s7,s2
      state = 0;
 880:	4981                	li	s3,0
 882:	b5d1                	j	746 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
 884:	008b8913          	add	s2,s7,8
 888:	4681                	li	a3,0
 88a:	4629                	li	a2,10
 88c:	000ba583          	lw	a1,0(s7)
 890:	855a                	mv	a0,s6
 892:	dc1ff0ef          	jal	652 <printint>
        i += 1;
 896:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 898:	8bca                	mv	s7,s2
      state = 0;
 89a:	4981                	li	s3,0
        i += 1;
 89c:	b56d                	j	746 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
 89e:	008b8913          	add	s2,s7,8
 8a2:	4681                	li	a3,0
 8a4:	4629                	li	a2,10
 8a6:	000ba583          	lw	a1,0(s7)
 8aa:	855a                	mv	a0,s6
 8ac:	da7ff0ef          	jal	652 <printint>
        i += 2;
 8b0:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 8b2:	8bca                	mv	s7,s2
      state = 0;
 8b4:	4981                	li	s3,0
        i += 2;
 8b6:	bd41                	j	746 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 16, 0);
 8b8:	008b8913          	add	s2,s7,8
 8bc:	4681                	li	a3,0
 8be:	4641                	li	a2,16
 8c0:	000ba583          	lw	a1,0(s7)
 8c4:	855a                	mv	a0,s6
 8c6:	d8dff0ef          	jal	652 <printint>
 8ca:	8bca                	mv	s7,s2
      state = 0;
 8cc:	4981                	li	s3,0
 8ce:	bda5                	j	746 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 16, 0);
 8d0:	008b8913          	add	s2,s7,8
 8d4:	4681                	li	a3,0
 8d6:	4641                	li	a2,16
 8d8:	000ba583          	lw	a1,0(s7)
 8dc:	855a                	mv	a0,s6
 8de:	d75ff0ef          	jal	652 <printint>
        i += 1;
 8e2:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 8e4:	8bca                	mv	s7,s2
      state = 0;
 8e6:	4981                	li	s3,0
        i += 1;
 8e8:	bdb9                	j	746 <vprintf+0x4c>
        printptr(fd, va_arg(ap, uint64));
 8ea:	008b8d13          	add	s10,s7,8
 8ee:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 8f2:	03000593          	li	a1,48
 8f6:	855a                	mv	a0,s6
 8f8:	d3dff0ef          	jal	634 <putc>
  putc(fd, 'x');
 8fc:	07800593          	li	a1,120
 900:	855a                	mv	a0,s6
 902:	d33ff0ef          	jal	634 <putc>
 906:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 908:	00000b97          	auipc	s7,0x0
 90c:	310b8b93          	add	s7,s7,784 # c18 <digits>
 910:	03c9d793          	srl	a5,s3,0x3c
 914:	97de                	add	a5,a5,s7
 916:	0007c583          	lbu	a1,0(a5)
 91a:	855a                	mv	a0,s6
 91c:	d19ff0ef          	jal	634 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 920:	0992                	sll	s3,s3,0x4
 922:	397d                	addw	s2,s2,-1
 924:	fe0916e3          	bnez	s2,910 <vprintf+0x216>
        printptr(fd, va_arg(ap, uint64));
 928:	8bea                	mv	s7,s10
      state = 0;
 92a:	4981                	li	s3,0
 92c:	bd29                	j	746 <vprintf+0x4c>
        if((s = va_arg(ap, char*)) == 0)
 92e:	008b8993          	add	s3,s7,8
 932:	000bb903          	ld	s2,0(s7)
 936:	00090f63          	beqz	s2,954 <vprintf+0x25a>
        for(; *s; s++)
 93a:	00094583          	lbu	a1,0(s2)
 93e:	c195                	beqz	a1,962 <vprintf+0x268>
          putc(fd, *s);
 940:	855a                	mv	a0,s6
 942:	cf3ff0ef          	jal	634 <putc>
        for(; *s; s++)
 946:	0905                	add	s2,s2,1
 948:	00094583          	lbu	a1,0(s2)
 94c:	f9f5                	bnez	a1,940 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 94e:	8bce                	mv	s7,s3
      state = 0;
 950:	4981                	li	s3,0
 952:	bbd5                	j	746 <vprintf+0x4c>
          s = "(null)";
 954:	00000917          	auipc	s2,0x0
 958:	2bc90913          	add	s2,s2,700 # c10 <malloc+0x1ae>
        for(; *s; s++)
 95c:	02800593          	li	a1,40
 960:	b7c5                	j	940 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 962:	8bce                	mv	s7,s3
      state = 0;
 964:	4981                	li	s3,0
 966:	b3c5                	j	746 <vprintf+0x4c>
    }
  }
}
 968:	60e6                	ld	ra,88(sp)
 96a:	6446                	ld	s0,80(sp)
 96c:	64a6                	ld	s1,72(sp)
 96e:	6906                	ld	s2,64(sp)
 970:	79e2                	ld	s3,56(sp)
 972:	7a42                	ld	s4,48(sp)
 974:	7aa2                	ld	s5,40(sp)
 976:	7b02                	ld	s6,32(sp)
 978:	6be2                	ld	s7,24(sp)
 97a:	6c42                	ld	s8,16(sp)
 97c:	6ca2                	ld	s9,8(sp)
 97e:	6d02                	ld	s10,0(sp)
 980:	6125                	add	sp,sp,96
 982:	8082                	ret

0000000000000984 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 984:	715d                	add	sp,sp,-80
 986:	ec06                	sd	ra,24(sp)
 988:	e822                	sd	s0,16(sp)
 98a:	1000                	add	s0,sp,32
 98c:	e010                	sd	a2,0(s0)
 98e:	e414                	sd	a3,8(s0)
 990:	e818                	sd	a4,16(s0)
 992:	ec1c                	sd	a5,24(s0)
 994:	03043023          	sd	a6,32(s0)
 998:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 99c:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 9a0:	8622                	mv	a2,s0
 9a2:	d59ff0ef          	jal	6fa <vprintf>
}
 9a6:	60e2                	ld	ra,24(sp)
 9a8:	6442                	ld	s0,16(sp)
 9aa:	6161                	add	sp,sp,80
 9ac:	8082                	ret

00000000000009ae <printf>:

void
printf(const char *fmt, ...)
{
 9ae:	711d                	add	sp,sp,-96
 9b0:	ec06                	sd	ra,24(sp)
 9b2:	e822                	sd	s0,16(sp)
 9b4:	1000                	add	s0,sp,32
 9b6:	e40c                	sd	a1,8(s0)
 9b8:	e810                	sd	a2,16(s0)
 9ba:	ec14                	sd	a3,24(s0)
 9bc:	f018                	sd	a4,32(s0)
 9be:	f41c                	sd	a5,40(s0)
 9c0:	03043823          	sd	a6,48(s0)
 9c4:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 9c8:	00840613          	add	a2,s0,8
 9cc:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 9d0:	85aa                	mv	a1,a0
 9d2:	4505                	li	a0,1
 9d4:	d27ff0ef          	jal	6fa <vprintf>
}
 9d8:	60e2                	ld	ra,24(sp)
 9da:	6442                	ld	s0,16(sp)
 9dc:	6125                	add	sp,sp,96
 9de:	8082                	ret

00000000000009e0 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 9e0:	1141                	add	sp,sp,-16
 9e2:	e422                	sd	s0,8(sp)
 9e4:	0800                	add	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 9e6:	ff050693          	add	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9ea:	00000797          	auipc	a5,0x0
 9ee:	6167b783          	ld	a5,1558(a5) # 1000 <freep>
 9f2:	a02d                	j	a1c <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 9f4:	4618                	lw	a4,8(a2)
 9f6:	9f2d                	addw	a4,a4,a1
 9f8:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 9fc:	6398                	ld	a4,0(a5)
 9fe:	6310                	ld	a2,0(a4)
 a00:	a83d                	j	a3e <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 a02:	ff852703          	lw	a4,-8(a0)
 a06:	9f31                	addw	a4,a4,a2
 a08:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 a0a:	ff053683          	ld	a3,-16(a0)
 a0e:	a091                	j	a52 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a10:	6398                	ld	a4,0(a5)
 a12:	00e7e463          	bltu	a5,a4,a1a <free+0x3a>
 a16:	00e6ea63          	bltu	a3,a4,a2a <free+0x4a>
{
 a1a:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a1c:	fed7fae3          	bgeu	a5,a3,a10 <free+0x30>
 a20:	6398                	ld	a4,0(a5)
 a22:	00e6e463          	bltu	a3,a4,a2a <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a26:	fee7eae3          	bltu	a5,a4,a1a <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 a2a:	ff852583          	lw	a1,-8(a0)
 a2e:	6390                	ld	a2,0(a5)
 a30:	02059813          	sll	a6,a1,0x20
 a34:	01c85713          	srl	a4,a6,0x1c
 a38:	9736                	add	a4,a4,a3
 a3a:	fae60de3          	beq	a2,a4,9f4 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 a3e:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 a42:	4790                	lw	a2,8(a5)
 a44:	02061593          	sll	a1,a2,0x20
 a48:	01c5d713          	srl	a4,a1,0x1c
 a4c:	973e                	add	a4,a4,a5
 a4e:	fae68ae3          	beq	a3,a4,a02 <free+0x22>
    p->s.ptr = bp->s.ptr;
 a52:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 a54:	00000717          	auipc	a4,0x0
 a58:	5af73623          	sd	a5,1452(a4) # 1000 <freep>
}
 a5c:	6422                	ld	s0,8(sp)
 a5e:	0141                	add	sp,sp,16
 a60:	8082                	ret

0000000000000a62 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 a62:	7139                	add	sp,sp,-64
 a64:	fc06                	sd	ra,56(sp)
 a66:	f822                	sd	s0,48(sp)
 a68:	f426                	sd	s1,40(sp)
 a6a:	f04a                	sd	s2,32(sp)
 a6c:	ec4e                	sd	s3,24(sp)
 a6e:	e852                	sd	s4,16(sp)
 a70:	e456                	sd	s5,8(sp)
 a72:	e05a                	sd	s6,0(sp)
 a74:	0080                	add	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 a76:	02051493          	sll	s1,a0,0x20
 a7a:	9081                	srl	s1,s1,0x20
 a7c:	04bd                	add	s1,s1,15
 a7e:	8091                	srl	s1,s1,0x4
 a80:	0014899b          	addw	s3,s1,1
 a84:	0485                	add	s1,s1,1
  if((prevp = freep) == 0){
 a86:	00000517          	auipc	a0,0x0
 a8a:	57a53503          	ld	a0,1402(a0) # 1000 <freep>
 a8e:	c515                	beqz	a0,aba <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a90:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a92:	4798                	lw	a4,8(a5)
 a94:	02977f63          	bgeu	a4,s1,ad2 <malloc+0x70>
  if(nu < 4096)
 a98:	8a4e                	mv	s4,s3
 a9a:	0009871b          	sext.w	a4,s3
 a9e:	6685                	lui	a3,0x1
 aa0:	00d77363          	bgeu	a4,a3,aa6 <malloc+0x44>
 aa4:	6a05                	lui	s4,0x1
 aa6:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 aaa:	004a1a1b          	sllw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 aae:	00000917          	auipc	s2,0x0
 ab2:	55290913          	add	s2,s2,1362 # 1000 <freep>
  if(p == (char*)-1)
 ab6:	5afd                	li	s5,-1
 ab8:	a885                	j	b28 <malloc+0xc6>
    base.s.ptr = freep = prevp = &base;
 aba:	00000797          	auipc	a5,0x0
 abe:	56e78793          	add	a5,a5,1390 # 1028 <base>
 ac2:	00000717          	auipc	a4,0x0
 ac6:	52f73f23          	sd	a5,1342(a4) # 1000 <freep>
 aca:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 acc:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 ad0:	b7e1                	j	a98 <malloc+0x36>
      if(p->s.size == nunits)
 ad2:	02e48c63          	beq	s1,a4,b0a <malloc+0xa8>
        p->s.size -= nunits;
 ad6:	4137073b          	subw	a4,a4,s3
 ada:	c798                	sw	a4,8(a5)
        p += p->s.size;
 adc:	02071693          	sll	a3,a4,0x20
 ae0:	01c6d713          	srl	a4,a3,0x1c
 ae4:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 ae6:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 aea:	00000717          	auipc	a4,0x0
 aee:	50a73b23          	sd	a0,1302(a4) # 1000 <freep>
      return (void*)(p + 1);
 af2:	01078513          	add	a0,a5,16
      if((p = morecore(nunits)) == 0)
        return 0;
  }
}
 af6:	70e2                	ld	ra,56(sp)
 af8:	7442                	ld	s0,48(sp)
 afa:	74a2                	ld	s1,40(sp)
 afc:	7902                	ld	s2,32(sp)
 afe:	69e2                	ld	s3,24(sp)
 b00:	6a42                	ld	s4,16(sp)
 b02:	6aa2                	ld	s5,8(sp)
 b04:	6b02                	ld	s6,0(sp)
 b06:	6121                	add	sp,sp,64
 b08:	8082                	ret
        prevp->s.ptr = p->s.ptr;
 b0a:	6398                	ld	a4,0(a5)
 b0c:	e118                	sd	a4,0(a0)
 b0e:	bff1                	j	aea <malloc+0x88>
  hp->s.size = nu;
 b10:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 b14:	0541                	add	a0,a0,16
 b16:	ecbff0ef          	jal	9e0 <free>
  return freep;
 b1a:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 b1e:	dd61                	beqz	a0,af6 <malloc+0x94>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 b20:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 b22:	4798                	lw	a4,8(a5)
 b24:	fa9777e3          	bgeu	a4,s1,ad2 <malloc+0x70>
    if(p == freep)
 b28:	00093703          	ld	a4,0(s2)
 b2c:	853e                	mv	a0,a5
 b2e:	fef719e3          	bne	a4,a5,b20 <malloc+0xbe>
  p = sbrk(nu * sizeof(Header));
 b32:	8552                	mv	a0,s4
 b34:	ad1ff0ef          	jal	604 <sbrk>
  if(p == (char*)-1)
 b38:	fd551ce3          	bne	a0,s5,b10 <malloc+0xae>
        return 0;
 b3c:	4501                	li	a0,0
 b3e:	bf65                	j	af6 <malloc+0x94>
