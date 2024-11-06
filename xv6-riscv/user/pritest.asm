
user/_pritest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
// In user/pritest.c
#include "kernel/types.h"
#include "user/user.h"

int main(int argc, char* argv[]){
   0:	711d                	add	sp,sp,-96
   2:	ec86                	sd	ra,88(sp)
   4:	e8a2                	sd	s0,80(sp)
   6:	e4a6                	sd	s1,72(sp)
   8:	e0ca                	sd	s2,64(sp)
   a:	1080                	add	s0,sp,96
    int numchild = 2;  // Number of children to create
    char *args[5];
    int pid;           // Process id returned from fork
    char childnum[10]; // String used as an arg for exec

    if (argc < 2){
   c:	4785                	li	a5,1
   e:	02a7d763          	bge	a5,a0,3c <main+0x3c>
        printf("Usage: pritest number_to_count_to [number_of_children]\n");
        return 0; // return zero if printing usage
    } else {
        args[1] = argv[1];  // pass the number to count to as arg
  12:	659c                	ld	a5,8(a1)
  14:	fcf43023          	sd	a5,-64(s0)
        if (argc >= 3) { // if there are going to be more than two children
  18:	4789                	li	a5,2
  1a:	02a7c863          	blt	a5,a0,4a <main+0x4a>
            numchild = atoi(argv[2]);
        }
    }
    args[0] = "prichi";  // Set the program name to prichi
  1e:	00001797          	auipc	a5,0x1
  22:	9ca78793          	add	a5,a5,-1590 # 9e8 <malloc+0x118>
  26:	faf43c23          	sd	a5,-72(s0)
    args[2] = childnum;  // Optional child number argument
  2a:	fa840793          	add	a5,s0,-88
  2e:	fcf43423          	sd	a5,-56(s0)
    args[3] = (char *) 0; // End of arguments
  32:	fc043823          	sd	zero,-48(s0)
    int numchild = 2;  // Number of children to create
  36:	4909                	li	s2,2
  38:	4481                	li	s1,0
  3a:	a825                	j	72 <main+0x72>
        printf("Usage: pritest number_to_count_to [number_of_children]\n");
  3c:	00001517          	auipc	a0,0x1
  40:	97450513          	add	a0,a0,-1676 # 9b0 <malloc+0xe0>
  44:	7d8000ef          	jal	81c <printf>
        return 0; // return zero if printing usage
  48:	a0a1                	j	90 <main+0x90>
            numchild = atoi(argv[2]);
  4a:	6988                	ld	a0,16(a1)
  4c:	1f8000ef          	jal	244 <atoi>
  50:	892a                	mv	s2,a0
    args[0] = "prichi";  // Set the program name to prichi
  52:	00001797          	auipc	a5,0x1
  56:	99678793          	add	a5,a5,-1642 # 9e8 <malloc+0x118>
  5a:	faf43c23          	sd	a5,-72(s0)
    args[2] = childnum;  // Optional child number argument
  5e:	fa840793          	add	a5,s0,-88
  62:	fcf43423          	sd	a5,-56(s0)
    args[3] = (char *) 0; // End of arguments
  66:	fc043823          	sd	zero,-48(s0)

    // Now we create the child processes and exec them
    for (i=0; i<numchild; i++){
  6a:	fca047e3          	bgtz	a0,38 <main+0x38>
  6e:	a00d                	j	90 <main+0x90>
  70:	84be                	mv	s1,a5
        pid = fork();
  72:	370000ef          	jal	3e2 <fork>
        if (pid == 0){    // Child process
  76:	c505                	beqz	a0,9e <main+0x9e>
    for (i=0; i<numchild; i++){
  78:	0014879b          	addw	a5,s1,1
  7c:	ff279ae3          	bne	a5,s2,70 <main+0x70>
            printf("Failed to exec prichi\n");
            exit(-1);
        }
    }
    // Wait for all children to prevent zombies
    for (i=0; i<numchild; i++) {
  80:	4901                	li	s2,0
        wait(0);
  82:	4501                	li	a0,0
  84:	36e000ef          	jal	3f2 <wait>
    for (i=0; i<numchild; i++) {
  88:	87ca                	mv	a5,s2
  8a:	2905                	addw	s2,s2,1
  8c:	fef49be3          	bne	s1,a5,82 <main+0x82>
    }
    return 0;
}
  90:	4501                	li	a0,0
  92:	60e6                	ld	ra,88(sp)
  94:	6446                	ld	s0,80(sp)
  96:	64a6                	ld	s1,72(sp)
  98:	6906                	ld	s2,64(sp)
  9a:	6125                	add	sp,sp,96
  9c:	8082                	ret
            strcpy(childnum, itoa(i)); // get the child num
  9e:	8526                	mv	a0,s1
  a0:	1ec000ef          	jal	28c <itoa>
  a4:	85aa                	mv	a1,a0
  a6:	fa840513          	add	a0,s0,-88
  aa:	038000ef          	jal	e2 <strcpy>
            exec("prichi", args);
  ae:	fb840593          	add	a1,s0,-72
  b2:	00001517          	auipc	a0,0x1
  b6:	93650513          	add	a0,a0,-1738 # 9e8 <malloc+0x118>
  ba:	368000ef          	jal	422 <exec>
            printf("Failed to exec prichi\n");
  be:	00001517          	auipc	a0,0x1
  c2:	93250513          	add	a0,a0,-1742 # 9f0 <malloc+0x120>
  c6:	756000ef          	jal	81c <printf>
            exit(-1);
  ca:	557d                	li	a0,-1
  cc:	31e000ef          	jal	3ea <exit>

00000000000000d0 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start()
{
  d0:	1141                	add	sp,sp,-16
  d2:	e406                	sd	ra,8(sp)
  d4:	e022                	sd	s0,0(sp)
  d6:	0800                	add	s0,sp,16
  extern int main();
  main();
  d8:	f29ff0ef          	jal	0 <main>
  exit(0);
  dc:	4501                	li	a0,0
  de:	30c000ef          	jal	3ea <exit>

00000000000000e2 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
  e2:	1141                	add	sp,sp,-16
  e4:	e422                	sd	s0,8(sp)
  e6:	0800                	add	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
  e8:	87aa                	mv	a5,a0
  ea:	0585                	add	a1,a1,1
  ec:	0785                	add	a5,a5,1
  ee:	fff5c703          	lbu	a4,-1(a1)
  f2:	fee78fa3          	sb	a4,-1(a5)
  f6:	fb75                	bnez	a4,ea <strcpy+0x8>
    ;
  return os;
}
  f8:	6422                	ld	s0,8(sp)
  fa:	0141                	add	sp,sp,16
  fc:	8082                	ret

00000000000000fe <strcmp>:

int
strcmp(const char *p, const char *q)
{
  fe:	1141                	add	sp,sp,-16
 100:	e422                	sd	s0,8(sp)
 102:	0800                	add	s0,sp,16
  while(*p && *p == *q)
 104:	00054783          	lbu	a5,0(a0)
 108:	cb91                	beqz	a5,11c <strcmp+0x1e>
 10a:	0005c703          	lbu	a4,0(a1)
 10e:	00f71763          	bne	a4,a5,11c <strcmp+0x1e>
    p++, q++;
 112:	0505                	add	a0,a0,1
 114:	0585                	add	a1,a1,1
  while(*p && *p == *q)
 116:	00054783          	lbu	a5,0(a0)
 11a:	fbe5                	bnez	a5,10a <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 11c:	0005c503          	lbu	a0,0(a1)
}
 120:	40a7853b          	subw	a0,a5,a0
 124:	6422                	ld	s0,8(sp)
 126:	0141                	add	sp,sp,16
 128:	8082                	ret

000000000000012a <strlen>:

uint
strlen(const char *s)
{
 12a:	1141                	add	sp,sp,-16
 12c:	e422                	sd	s0,8(sp)
 12e:	0800                	add	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 130:	00054783          	lbu	a5,0(a0)
 134:	cf91                	beqz	a5,150 <strlen+0x26>
 136:	0505                	add	a0,a0,1
 138:	87aa                	mv	a5,a0
 13a:	86be                	mv	a3,a5
 13c:	0785                	add	a5,a5,1
 13e:	fff7c703          	lbu	a4,-1(a5)
 142:	ff65                	bnez	a4,13a <strlen+0x10>
 144:	40a6853b          	subw	a0,a3,a0
 148:	2505                	addw	a0,a0,1
    ;
  return n;
}
 14a:	6422                	ld	s0,8(sp)
 14c:	0141                	add	sp,sp,16
 14e:	8082                	ret
  for(n = 0; s[n]; n++)
 150:	4501                	li	a0,0
 152:	bfe5                	j	14a <strlen+0x20>

0000000000000154 <memset>:

void*
memset(void *dst, int c, uint n)
{
 154:	1141                	add	sp,sp,-16
 156:	e422                	sd	s0,8(sp)
 158:	0800                	add	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 15a:	ca19                	beqz	a2,170 <memset+0x1c>
 15c:	87aa                	mv	a5,a0
 15e:	1602                	sll	a2,a2,0x20
 160:	9201                	srl	a2,a2,0x20
 162:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 166:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 16a:	0785                	add	a5,a5,1
 16c:	fee79de3          	bne	a5,a4,166 <memset+0x12>
  }
  return dst;
}
 170:	6422                	ld	s0,8(sp)
 172:	0141                	add	sp,sp,16
 174:	8082                	ret

0000000000000176 <strchr>:

char*
strchr(const char *s, char c)
{
 176:	1141                	add	sp,sp,-16
 178:	e422                	sd	s0,8(sp)
 17a:	0800                	add	s0,sp,16
  for(; *s; s++)
 17c:	00054783          	lbu	a5,0(a0)
 180:	cb99                	beqz	a5,196 <strchr+0x20>
    if(*s == c)
 182:	00f58763          	beq	a1,a5,190 <strchr+0x1a>
  for(; *s; s++)
 186:	0505                	add	a0,a0,1
 188:	00054783          	lbu	a5,0(a0)
 18c:	fbfd                	bnez	a5,182 <strchr+0xc>
      return (char*)s;
  return 0;
 18e:	4501                	li	a0,0
}
 190:	6422                	ld	s0,8(sp)
 192:	0141                	add	sp,sp,16
 194:	8082                	ret
  return 0;
 196:	4501                	li	a0,0
 198:	bfe5                	j	190 <strchr+0x1a>

000000000000019a <gets>:

char*
gets(char *buf, int max)
{
 19a:	711d                	add	sp,sp,-96
 19c:	ec86                	sd	ra,88(sp)
 19e:	e8a2                	sd	s0,80(sp)
 1a0:	e4a6                	sd	s1,72(sp)
 1a2:	e0ca                	sd	s2,64(sp)
 1a4:	fc4e                	sd	s3,56(sp)
 1a6:	f852                	sd	s4,48(sp)
 1a8:	f456                	sd	s5,40(sp)
 1aa:	f05a                	sd	s6,32(sp)
 1ac:	ec5e                	sd	s7,24(sp)
 1ae:	1080                	add	s0,sp,96
 1b0:	8baa                	mv	s7,a0
 1b2:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 1b4:	892a                	mv	s2,a0
 1b6:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 1b8:	4aa9                	li	s5,10
 1ba:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 1bc:	89a6                	mv	s3,s1
 1be:	2485                	addw	s1,s1,1
 1c0:	0344d663          	bge	s1,s4,1ec <gets+0x52>
    cc = read(0, &c, 1);
 1c4:	4605                	li	a2,1
 1c6:	faf40593          	add	a1,s0,-81
 1ca:	4501                	li	a0,0
 1cc:	236000ef          	jal	402 <read>
    if(cc < 1)
 1d0:	00a05e63          	blez	a0,1ec <gets+0x52>
    buf[i++] = c;
 1d4:	faf44783          	lbu	a5,-81(s0)
 1d8:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 1dc:	01578763          	beq	a5,s5,1ea <gets+0x50>
 1e0:	0905                	add	s2,s2,1
 1e2:	fd679de3          	bne	a5,s6,1bc <gets+0x22>
  for(i=0; i+1 < max; ){
 1e6:	89a6                	mv	s3,s1
 1e8:	a011                	j	1ec <gets+0x52>
 1ea:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 1ec:	99de                	add	s3,s3,s7
 1ee:	00098023          	sb	zero,0(s3)
  return buf;
}
 1f2:	855e                	mv	a0,s7
 1f4:	60e6                	ld	ra,88(sp)
 1f6:	6446                	ld	s0,80(sp)
 1f8:	64a6                	ld	s1,72(sp)
 1fa:	6906                	ld	s2,64(sp)
 1fc:	79e2                	ld	s3,56(sp)
 1fe:	7a42                	ld	s4,48(sp)
 200:	7aa2                	ld	s5,40(sp)
 202:	7b02                	ld	s6,32(sp)
 204:	6be2                	ld	s7,24(sp)
 206:	6125                	add	sp,sp,96
 208:	8082                	ret

000000000000020a <stat>:

int
stat(const char *n, struct stat *st)
{
 20a:	1101                	add	sp,sp,-32
 20c:	ec06                	sd	ra,24(sp)
 20e:	e822                	sd	s0,16(sp)
 210:	e426                	sd	s1,8(sp)
 212:	e04a                	sd	s2,0(sp)
 214:	1000                	add	s0,sp,32
 216:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 218:	4581                	li	a1,0
 21a:	210000ef          	jal	42a <open>
  if(fd < 0)
 21e:	02054163          	bltz	a0,240 <stat+0x36>
 222:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 224:	85ca                	mv	a1,s2
 226:	21c000ef          	jal	442 <fstat>
 22a:	892a                	mv	s2,a0
  close(fd);
 22c:	8526                	mv	a0,s1
 22e:	1e4000ef          	jal	412 <close>
  return r;
}
 232:	854a                	mv	a0,s2
 234:	60e2                	ld	ra,24(sp)
 236:	6442                	ld	s0,16(sp)
 238:	64a2                	ld	s1,8(sp)
 23a:	6902                	ld	s2,0(sp)
 23c:	6105                	add	sp,sp,32
 23e:	8082                	ret
    return -1;
 240:	597d                	li	s2,-1
 242:	bfc5                	j	232 <stat+0x28>

0000000000000244 <atoi>:

int
atoi(const char *s)
{
 244:	1141                	add	sp,sp,-16
 246:	e422                	sd	s0,8(sp)
 248:	0800                	add	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 24a:	00054683          	lbu	a3,0(a0)
 24e:	fd06879b          	addw	a5,a3,-48
 252:	0ff7f793          	zext.b	a5,a5
 256:	4625                	li	a2,9
 258:	02f66863          	bltu	a2,a5,288 <atoi+0x44>
 25c:	872a                	mv	a4,a0
  n = 0;
 25e:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 260:	0705                	add	a4,a4,1
 262:	0025179b          	sllw	a5,a0,0x2
 266:	9fa9                	addw	a5,a5,a0
 268:	0017979b          	sllw	a5,a5,0x1
 26c:	9fb5                	addw	a5,a5,a3
 26e:	fd07851b          	addw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 272:	00074683          	lbu	a3,0(a4)
 276:	fd06879b          	addw	a5,a3,-48
 27a:	0ff7f793          	zext.b	a5,a5
 27e:	fef671e3          	bgeu	a2,a5,260 <atoi+0x1c>
  return n;
}
 282:	6422                	ld	s0,8(sp)
 284:	0141                	add	sp,sp,16
 286:	8082                	ret
  n = 0;
 288:	4501                	li	a0,0
 28a:	bfe5                	j	282 <atoi+0x3e>

000000000000028c <itoa>:

char * itoa(int num) {
 28c:	1141                	add	sp,sp,-16
 28e:	e422                	sd	s0,8(sp)
 290:	0800                	add	s0,sp,16
	int i = 0;           // index for string when adding digits
	int start, end;      // used to reverse the digits;
	int isneg = (num < 0); // integer (boolean) indicating num is negative
	char tmpchar;        // temp variable used to swap characters

	if (num == 0) { // zero is a special case
 292:	cd35                	beqz	a0,30e <itoa+0x82>
 294:	00001617          	auipc	a2,0x1
 298:	d7c60613          	add	a2,a2,-644 # 1010 <str.0>
 29c:	85b2                	mv	a1,a2
 29e:	872a                	mv	a4,a0
	int i = 0;           // index for string when adding digits
 2a0:	4781                	li	a5,0
		str[i] = '\0'; // NULL terminate string
		return str; // return with the string, "0"
	}     // None of the rest executes for zero

	while (num != 0) { // not zero, convert each digit
		str[i++] = (num % 10) + '0'; // add ASCII char in reverse order
 2a2:	4829                	li	a6,10
 2a4:	88be                	mv	a7,a5
 2a6:	2785                	addw	a5,a5,1
 2a8:	030766bb          	remw	a3,a4,a6
 2ac:	0306869b          	addw	a3,a3,48
 2b0:	00d58023          	sb	a3,0(a1)
		num = num / 10; // go to next digit
 2b4:	0307473b          	divw	a4,a4,a6
	while (num != 0) { // not zero, convert each digit
 2b8:	0585                	add	a1,a1,1
 2ba:	f76d                	bnez	a4,2a4 <itoa+0x18>
	}

	if (isneg) str[i++] = '-'; // if negative add the minus sign
 2bc:	06054463          	bltz	a0,324 <itoa+0x98>
	str[i] = '\0'; // NULL terminate the string
 2c0:	00001717          	auipc	a4,0x1
 2c4:	d5070713          	add	a4,a4,-688 # 1010 <str.0>
 2c8:	973e                	add	a4,a4,a5
 2ca:	00070023          	sb	zero,0(a4)

	// now reverse the string
	start = 0; // initialize start and end to the first and last ASCII
	end = i - 1; // character positions (not the NULL)
 2ce:	fff7859b          	addw	a1,a5,-1
	while (start < end) { // swap the char at end with the one at start
 2d2:	02b05763          	blez	a1,300 <itoa+0x74>
 2d6:	86ba                	mv	a3,a4
 2d8:	fff7871b          	addw	a4,a5,-1
		tmpchar = str[start];
 2dc:	00064783          	lbu	a5,0(a2)
		str[start] = str[end];
 2e0:	fff6c503          	lbu	a0,-1(a3)
 2e4:	00a60023          	sb	a0,0(a2)
		str[end] = tmpchar;
 2e8:	fef68fa3          	sb	a5,-1(a3)
		start++;
		end--;
 2ec:	fff5879b          	addw	a5,a1,-1
 2f0:	0007859b          	sext.w	a1,a5
	while (start < end) { // swap the char at end with the one at start
 2f4:	0605                	add	a2,a2,1
 2f6:	16fd                	add	a3,a3,-1
 2f8:	40f707bb          	subw	a5,a4,a5
 2fc:	feb7c0e3          	blt	a5,a1,2dc <itoa+0x50>
	}
	return str;
}
 300:	00001517          	auipc	a0,0x1
 304:	d1050513          	add	a0,a0,-752 # 1010 <str.0>
 308:	6422                	ld	s0,8(sp)
 30a:	0141                	add	sp,sp,16
 30c:	8082                	ret
		str[i++] = '0'; // set string to "0"
 30e:	00001797          	auipc	a5,0x1
 312:	d0278793          	add	a5,a5,-766 # 1010 <str.0>
 316:	03000713          	li	a4,48
 31a:	00e78023          	sb	a4,0(a5)
		str[i] = '\0'; // NULL terminate string
 31e:	000780a3          	sb	zero,1(a5)
		return str; // return with the string, "0"
 322:	bff9                	j	300 <itoa+0x74>
	if (isneg) str[i++] = '-'; // if negative add the minus sign
 324:	00001717          	auipc	a4,0x1
 328:	cec70713          	add	a4,a4,-788 # 1010 <str.0>
 32c:	97ba                	add	a5,a5,a4
 32e:	02d00713          	li	a4,45
 332:	00e78023          	sb	a4,0(a5)
 336:	0028879b          	addw	a5,a7,2
 33a:	b759                	j	2c0 <itoa+0x34>

000000000000033c <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 33c:	1141                	add	sp,sp,-16
 33e:	e422                	sd	s0,8(sp)
 340:	0800                	add	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 342:	02b57463          	bgeu	a0,a1,36a <memmove+0x2e>
    while(n-- > 0)
 346:	00c05f63          	blez	a2,364 <memmove+0x28>
 34a:	1602                	sll	a2,a2,0x20
 34c:	9201                	srl	a2,a2,0x20
 34e:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 352:	872a                	mv	a4,a0
      *dst++ = *src++;
 354:	0585                	add	a1,a1,1
 356:	0705                	add	a4,a4,1
 358:	fff5c683          	lbu	a3,-1(a1)
 35c:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 360:	fee79ae3          	bne	a5,a4,354 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 364:	6422                	ld	s0,8(sp)
 366:	0141                	add	sp,sp,16
 368:	8082                	ret
    dst += n;
 36a:	00c50733          	add	a4,a0,a2
    src += n;
 36e:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 370:	fec05ae3          	blez	a2,364 <memmove+0x28>
 374:	fff6079b          	addw	a5,a2,-1
 378:	1782                	sll	a5,a5,0x20
 37a:	9381                	srl	a5,a5,0x20
 37c:	fff7c793          	not	a5,a5
 380:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 382:	15fd                	add	a1,a1,-1
 384:	177d                	add	a4,a4,-1
 386:	0005c683          	lbu	a3,0(a1)
 38a:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 38e:	fee79ae3          	bne	a5,a4,382 <memmove+0x46>
 392:	bfc9                	j	364 <memmove+0x28>

0000000000000394 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 394:	1141                	add	sp,sp,-16
 396:	e422                	sd	s0,8(sp)
 398:	0800                	add	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 39a:	ca05                	beqz	a2,3ca <memcmp+0x36>
 39c:	fff6069b          	addw	a3,a2,-1
 3a0:	1682                	sll	a3,a3,0x20
 3a2:	9281                	srl	a3,a3,0x20
 3a4:	0685                	add	a3,a3,1
 3a6:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 3a8:	00054783          	lbu	a5,0(a0)
 3ac:	0005c703          	lbu	a4,0(a1)
 3b0:	00e79863          	bne	a5,a4,3c0 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 3b4:	0505                	add	a0,a0,1
    p2++;
 3b6:	0585                	add	a1,a1,1
  while (n-- > 0) {
 3b8:	fed518e3          	bne	a0,a3,3a8 <memcmp+0x14>
  }
  return 0;
 3bc:	4501                	li	a0,0
 3be:	a019                	j	3c4 <memcmp+0x30>
      return *p1 - *p2;
 3c0:	40e7853b          	subw	a0,a5,a4
}
 3c4:	6422                	ld	s0,8(sp)
 3c6:	0141                	add	sp,sp,16
 3c8:	8082                	ret
  return 0;
 3ca:	4501                	li	a0,0
 3cc:	bfe5                	j	3c4 <memcmp+0x30>

00000000000003ce <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 3ce:	1141                	add	sp,sp,-16
 3d0:	e406                	sd	ra,8(sp)
 3d2:	e022                	sd	s0,0(sp)
 3d4:	0800                	add	s0,sp,16
  return memmove(dst, src, n);
 3d6:	f67ff0ef          	jal	33c <memmove>
}
 3da:	60a2                	ld	ra,8(sp)
 3dc:	6402                	ld	s0,0(sp)
 3de:	0141                	add	sp,sp,16
 3e0:	8082                	ret

00000000000003e2 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 3e2:	4885                	li	a7,1
 ecall
 3e4:	00000073          	ecall
 ret
 3e8:	8082                	ret

00000000000003ea <exit>:
.global exit
exit:
 li a7, SYS_exit
 3ea:	4889                	li	a7,2
 ecall
 3ec:	00000073          	ecall
 ret
 3f0:	8082                	ret

00000000000003f2 <wait>:
.global wait
wait:
 li a7, SYS_wait
 3f2:	488d                	li	a7,3
 ecall
 3f4:	00000073          	ecall
 ret
 3f8:	8082                	ret

00000000000003fa <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 3fa:	4891                	li	a7,4
 ecall
 3fc:	00000073          	ecall
 ret
 400:	8082                	ret

0000000000000402 <read>:
.global read
read:
 li a7, SYS_read
 402:	4895                	li	a7,5
 ecall
 404:	00000073          	ecall
 ret
 408:	8082                	ret

000000000000040a <write>:
.global write
write:
 li a7, SYS_write
 40a:	48c1                	li	a7,16
 ecall
 40c:	00000073          	ecall
 ret
 410:	8082                	ret

0000000000000412 <close>:
.global close
close:
 li a7, SYS_close
 412:	48d5                	li	a7,21
 ecall
 414:	00000073          	ecall
 ret
 418:	8082                	ret

000000000000041a <kill>:
.global kill
kill:
 li a7, SYS_kill
 41a:	4899                	li	a7,6
 ecall
 41c:	00000073          	ecall
 ret
 420:	8082                	ret

0000000000000422 <exec>:
.global exec
exec:
 li a7, SYS_exec
 422:	489d                	li	a7,7
 ecall
 424:	00000073          	ecall
 ret
 428:	8082                	ret

000000000000042a <open>:
.global open
open:
 li a7, SYS_open
 42a:	48bd                	li	a7,15
 ecall
 42c:	00000073          	ecall
 ret
 430:	8082                	ret

0000000000000432 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 432:	48c5                	li	a7,17
 ecall
 434:	00000073          	ecall
 ret
 438:	8082                	ret

000000000000043a <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 43a:	48c9                	li	a7,18
 ecall
 43c:	00000073          	ecall
 ret
 440:	8082                	ret

0000000000000442 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 442:	48a1                	li	a7,8
 ecall
 444:	00000073          	ecall
 ret
 448:	8082                	ret

000000000000044a <link>:
.global link
link:
 li a7, SYS_link
 44a:	48cd                	li	a7,19
 ecall
 44c:	00000073          	ecall
 ret
 450:	8082                	ret

0000000000000452 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 452:	48d1                	li	a7,20
 ecall
 454:	00000073          	ecall
 ret
 458:	8082                	ret

000000000000045a <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 45a:	48a5                	li	a7,9
 ecall
 45c:	00000073          	ecall
 ret
 460:	8082                	ret

0000000000000462 <dup>:
.global dup
dup:
 li a7, SYS_dup
 462:	48a9                	li	a7,10
 ecall
 464:	00000073          	ecall
 ret
 468:	8082                	ret

000000000000046a <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 46a:	48ad                	li	a7,11
 ecall
 46c:	00000073          	ecall
 ret
 470:	8082                	ret

0000000000000472 <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
 472:	48b1                	li	a7,12
 ecall
 474:	00000073          	ecall
 ret
 478:	8082                	ret

000000000000047a <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
 47a:	48b5                	li	a7,13
 ecall
 47c:	00000073          	ecall
 ret
 480:	8082                	ret

0000000000000482 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 482:	48b9                	li	a7,14
 ecall
 484:	00000073          	ecall
 ret
 488:	8082                	ret

000000000000048a <nice>:
.global nice
nice:
 li a7, SYS_nice
 48a:	48d9                	li	a7,22
 ecall
 48c:	00000073          	ecall
 ret
 490:	8082                	ret

0000000000000492 <getpri>:
.global getpri
getpri:
 li a7, SYS_getpri
 492:	48dd                	li	a7,23
 ecall
 494:	00000073          	ecall
 ret
 498:	8082                	ret

000000000000049a <setpri>:
.global setpri
setpri:
 li a7, SYS_setpri
 49a:	48e1                	li	a7,24
 ecall
 49c:	00000073          	ecall
 ret
 4a0:	8082                	ret

00000000000004a2 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 4a2:	1101                	add	sp,sp,-32
 4a4:	ec06                	sd	ra,24(sp)
 4a6:	e822                	sd	s0,16(sp)
 4a8:	1000                	add	s0,sp,32
 4aa:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 4ae:	4605                	li	a2,1
 4b0:	fef40593          	add	a1,s0,-17
 4b4:	f57ff0ef          	jal	40a <write>
}
 4b8:	60e2                	ld	ra,24(sp)
 4ba:	6442                	ld	s0,16(sp)
 4bc:	6105                	add	sp,sp,32
 4be:	8082                	ret

00000000000004c0 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 4c0:	7139                	add	sp,sp,-64
 4c2:	fc06                	sd	ra,56(sp)
 4c4:	f822                	sd	s0,48(sp)
 4c6:	f426                	sd	s1,40(sp)
 4c8:	f04a                	sd	s2,32(sp)
 4ca:	ec4e                	sd	s3,24(sp)
 4cc:	0080                	add	s0,sp,64
 4ce:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 4d0:	c299                	beqz	a3,4d6 <printint+0x16>
 4d2:	0805c763          	bltz	a1,560 <printint+0xa0>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
 4d6:	2581                	sext.w	a1,a1
  neg = 0;
 4d8:	4881                	li	a7,0
 4da:	fc040693          	add	a3,s0,-64
  }

  i = 0;
 4de:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 4e0:	2601                	sext.w	a2,a2
 4e2:	00000517          	auipc	a0,0x0
 4e6:	52e50513          	add	a0,a0,1326 # a10 <digits>
 4ea:	883a                	mv	a6,a4
 4ec:	2705                	addw	a4,a4,1
 4ee:	02c5f7bb          	remuw	a5,a1,a2
 4f2:	1782                	sll	a5,a5,0x20
 4f4:	9381                	srl	a5,a5,0x20
 4f6:	97aa                	add	a5,a5,a0
 4f8:	0007c783          	lbu	a5,0(a5)
 4fc:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 500:	0005879b          	sext.w	a5,a1
 504:	02c5d5bb          	divuw	a1,a1,a2
 508:	0685                	add	a3,a3,1
 50a:	fec7f0e3          	bgeu	a5,a2,4ea <printint+0x2a>
  if(neg)
 50e:	00088c63          	beqz	a7,526 <printint+0x66>
    buf[i++] = '-';
 512:	fd070793          	add	a5,a4,-48
 516:	00878733          	add	a4,a5,s0
 51a:	02d00793          	li	a5,45
 51e:	fef70823          	sb	a5,-16(a4)
 522:	0028071b          	addw	a4,a6,2

  while(--i >= 0)
 526:	02e05663          	blez	a4,552 <printint+0x92>
 52a:	fc040793          	add	a5,s0,-64
 52e:	00e78933          	add	s2,a5,a4
 532:	fff78993          	add	s3,a5,-1
 536:	99ba                	add	s3,s3,a4
 538:	377d                	addw	a4,a4,-1
 53a:	1702                	sll	a4,a4,0x20
 53c:	9301                	srl	a4,a4,0x20
 53e:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 542:	fff94583          	lbu	a1,-1(s2)
 546:	8526                	mv	a0,s1
 548:	f5bff0ef          	jal	4a2 <putc>
  while(--i >= 0)
 54c:	197d                	add	s2,s2,-1
 54e:	ff391ae3          	bne	s2,s3,542 <printint+0x82>
}
 552:	70e2                	ld	ra,56(sp)
 554:	7442                	ld	s0,48(sp)
 556:	74a2                	ld	s1,40(sp)
 558:	7902                	ld	s2,32(sp)
 55a:	69e2                	ld	s3,24(sp)
 55c:	6121                	add	sp,sp,64
 55e:	8082                	ret
    x = -xx;
 560:	40b005bb          	negw	a1,a1
    neg = 1;
 564:	4885                	li	a7,1
    x = -xx;
 566:	bf95                	j	4da <printint+0x1a>

0000000000000568 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 568:	711d                	add	sp,sp,-96
 56a:	ec86                	sd	ra,88(sp)
 56c:	e8a2                	sd	s0,80(sp)
 56e:	e4a6                	sd	s1,72(sp)
 570:	e0ca                	sd	s2,64(sp)
 572:	fc4e                	sd	s3,56(sp)
 574:	f852                	sd	s4,48(sp)
 576:	f456                	sd	s5,40(sp)
 578:	f05a                	sd	s6,32(sp)
 57a:	ec5e                	sd	s7,24(sp)
 57c:	e862                	sd	s8,16(sp)
 57e:	e466                	sd	s9,8(sp)
 580:	e06a                	sd	s10,0(sp)
 582:	1080                	add	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 584:	0005c903          	lbu	s2,0(a1)
 588:	24090763          	beqz	s2,7d6 <vprintf+0x26e>
 58c:	8b2a                	mv	s6,a0
 58e:	8a2e                	mv	s4,a1
 590:	8bb2                	mv	s7,a2
  state = 0;
 592:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 594:	4481                	li	s1,0
 596:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 598:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 59c:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 5a0:	06c00c93          	li	s9,108
 5a4:	a005                	j	5c4 <vprintf+0x5c>
        putc(fd, c0);
 5a6:	85ca                	mv	a1,s2
 5a8:	855a                	mv	a0,s6
 5aa:	ef9ff0ef          	jal	4a2 <putc>
 5ae:	a019                	j	5b4 <vprintf+0x4c>
    } else if(state == '%'){
 5b0:	03598263          	beq	s3,s5,5d4 <vprintf+0x6c>
  for(i = 0; fmt[i]; i++){
 5b4:	2485                	addw	s1,s1,1
 5b6:	8726                	mv	a4,s1
 5b8:	009a07b3          	add	a5,s4,s1
 5bc:	0007c903          	lbu	s2,0(a5)
 5c0:	20090b63          	beqz	s2,7d6 <vprintf+0x26e>
    c0 = fmt[i] & 0xff;
 5c4:	0009079b          	sext.w	a5,s2
    if(state == 0){
 5c8:	fe0994e3          	bnez	s3,5b0 <vprintf+0x48>
      if(c0 == '%'){
 5cc:	fd579de3          	bne	a5,s5,5a6 <vprintf+0x3e>
        state = '%';
 5d0:	89be                	mv	s3,a5
 5d2:	b7cd                	j	5b4 <vprintf+0x4c>
      if(c0) c1 = fmt[i+1] & 0xff;
 5d4:	c7c9                	beqz	a5,65e <vprintf+0xf6>
 5d6:	00ea06b3          	add	a3,s4,a4
 5da:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 5de:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 5e0:	c681                	beqz	a3,5e8 <vprintf+0x80>
 5e2:	9752                	add	a4,a4,s4
 5e4:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 5e8:	03878f63          	beq	a5,s8,626 <vprintf+0xbe>
      } else if(c0 == 'l' && c1 == 'd'){
 5ec:	05978963          	beq	a5,s9,63e <vprintf+0xd6>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 5f0:	07500713          	li	a4,117
 5f4:	0ee78363          	beq	a5,a4,6da <vprintf+0x172>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 5f8:	07800713          	li	a4,120
 5fc:	12e78563          	beq	a5,a4,726 <vprintf+0x1be>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 600:	07000713          	li	a4,112
 604:	14e78a63          	beq	a5,a4,758 <vprintf+0x1f0>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 's'){
 608:	07300713          	li	a4,115
 60c:	18e78863          	beq	a5,a4,79c <vprintf+0x234>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 610:	02500713          	li	a4,37
 614:	04e79563          	bne	a5,a4,65e <vprintf+0xf6>
        putc(fd, '%');
 618:	02500593          	li	a1,37
 61c:	855a                	mv	a0,s6
 61e:	e85ff0ef          	jal	4a2 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c);
      }
#endif
      state = 0;
 622:	4981                	li	s3,0
 624:	bf41                	j	5b4 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 1);
 626:	008b8913          	add	s2,s7,8
 62a:	4685                	li	a3,1
 62c:	4629                	li	a2,10
 62e:	000ba583          	lw	a1,0(s7)
 632:	855a                	mv	a0,s6
 634:	e8dff0ef          	jal	4c0 <printint>
 638:	8bca                	mv	s7,s2
      state = 0;
 63a:	4981                	li	s3,0
 63c:	bfa5                	j	5b4 <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'd'){
 63e:	06400793          	li	a5,100
 642:	02f68963          	beq	a3,a5,674 <vprintf+0x10c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 646:	06c00793          	li	a5,108
 64a:	04f68263          	beq	a3,a5,68e <vprintf+0x126>
      } else if(c0 == 'l' && c1 == 'u'){
 64e:	07500793          	li	a5,117
 652:	0af68063          	beq	a3,a5,6f2 <vprintf+0x18a>
      } else if(c0 == 'l' && c1 == 'x'){
 656:	07800793          	li	a5,120
 65a:	0ef68263          	beq	a3,a5,73e <vprintf+0x1d6>
        putc(fd, '%');
 65e:	02500593          	li	a1,37
 662:	855a                	mv	a0,s6
 664:	e3fff0ef          	jal	4a2 <putc>
        putc(fd, c0);
 668:	85ca                	mv	a1,s2
 66a:	855a                	mv	a0,s6
 66c:	e37ff0ef          	jal	4a2 <putc>
      state = 0;
 670:	4981                	li	s3,0
 672:	b789                	j	5b4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
 674:	008b8913          	add	s2,s7,8
 678:	4685                	li	a3,1
 67a:	4629                	li	a2,10
 67c:	000ba583          	lw	a1,0(s7)
 680:	855a                	mv	a0,s6
 682:	e3fff0ef          	jal	4c0 <printint>
        i += 1;
 686:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 688:	8bca                	mv	s7,s2
      state = 0;
 68a:	4981                	li	s3,0
        i += 1;
 68c:	b725                	j	5b4 <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 68e:	06400793          	li	a5,100
 692:	02f60763          	beq	a2,a5,6c0 <vprintf+0x158>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 696:	07500793          	li	a5,117
 69a:	06f60963          	beq	a2,a5,70c <vprintf+0x1a4>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 69e:	07800793          	li	a5,120
 6a2:	faf61ee3          	bne	a2,a5,65e <vprintf+0xf6>
        printint(fd, va_arg(ap, uint64), 16, 0);
 6a6:	008b8913          	add	s2,s7,8
 6aa:	4681                	li	a3,0
 6ac:	4641                	li	a2,16
 6ae:	000ba583          	lw	a1,0(s7)
 6b2:	855a                	mv	a0,s6
 6b4:	e0dff0ef          	jal	4c0 <printint>
        i += 2;
 6b8:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 6ba:	8bca                	mv	s7,s2
      state = 0;
 6bc:	4981                	li	s3,0
        i += 2;
 6be:	bddd                	j	5b4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6c0:	008b8913          	add	s2,s7,8
 6c4:	4685                	li	a3,1
 6c6:	4629                	li	a2,10
 6c8:	000ba583          	lw	a1,0(s7)
 6cc:	855a                	mv	a0,s6
 6ce:	df3ff0ef          	jal	4c0 <printint>
        i += 2;
 6d2:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 6d4:	8bca                	mv	s7,s2
      state = 0;
 6d6:	4981                	li	s3,0
        i += 2;
 6d8:	bdf1                	j	5b4 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 0);
 6da:	008b8913          	add	s2,s7,8
 6de:	4681                	li	a3,0
 6e0:	4629                	li	a2,10
 6e2:	000ba583          	lw	a1,0(s7)
 6e6:	855a                	mv	a0,s6
 6e8:	dd9ff0ef          	jal	4c0 <printint>
 6ec:	8bca                	mv	s7,s2
      state = 0;
 6ee:	4981                	li	s3,0
 6f0:	b5d1                	j	5b4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
 6f2:	008b8913          	add	s2,s7,8
 6f6:	4681                	li	a3,0
 6f8:	4629                	li	a2,10
 6fa:	000ba583          	lw	a1,0(s7)
 6fe:	855a                	mv	a0,s6
 700:	dc1ff0ef          	jal	4c0 <printint>
        i += 1;
 704:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 706:	8bca                	mv	s7,s2
      state = 0;
 708:	4981                	li	s3,0
        i += 1;
 70a:	b56d                	j	5b4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
 70c:	008b8913          	add	s2,s7,8
 710:	4681                	li	a3,0
 712:	4629                	li	a2,10
 714:	000ba583          	lw	a1,0(s7)
 718:	855a                	mv	a0,s6
 71a:	da7ff0ef          	jal	4c0 <printint>
        i += 2;
 71e:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 720:	8bca                	mv	s7,s2
      state = 0;
 722:	4981                	li	s3,0
        i += 2;
 724:	bd41                	j	5b4 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 16, 0);
 726:	008b8913          	add	s2,s7,8
 72a:	4681                	li	a3,0
 72c:	4641                	li	a2,16
 72e:	000ba583          	lw	a1,0(s7)
 732:	855a                	mv	a0,s6
 734:	d8dff0ef          	jal	4c0 <printint>
 738:	8bca                	mv	s7,s2
      state = 0;
 73a:	4981                	li	s3,0
 73c:	bda5                	j	5b4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 16, 0);
 73e:	008b8913          	add	s2,s7,8
 742:	4681                	li	a3,0
 744:	4641                	li	a2,16
 746:	000ba583          	lw	a1,0(s7)
 74a:	855a                	mv	a0,s6
 74c:	d75ff0ef          	jal	4c0 <printint>
        i += 1;
 750:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 752:	8bca                	mv	s7,s2
      state = 0;
 754:	4981                	li	s3,0
        i += 1;
 756:	bdb9                	j	5b4 <vprintf+0x4c>
        printptr(fd, va_arg(ap, uint64));
 758:	008b8d13          	add	s10,s7,8
 75c:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 760:	03000593          	li	a1,48
 764:	855a                	mv	a0,s6
 766:	d3dff0ef          	jal	4a2 <putc>
  putc(fd, 'x');
 76a:	07800593          	li	a1,120
 76e:	855a                	mv	a0,s6
 770:	d33ff0ef          	jal	4a2 <putc>
 774:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 776:	00000b97          	auipc	s7,0x0
 77a:	29ab8b93          	add	s7,s7,666 # a10 <digits>
 77e:	03c9d793          	srl	a5,s3,0x3c
 782:	97de                	add	a5,a5,s7
 784:	0007c583          	lbu	a1,0(a5)
 788:	855a                	mv	a0,s6
 78a:	d19ff0ef          	jal	4a2 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 78e:	0992                	sll	s3,s3,0x4
 790:	397d                	addw	s2,s2,-1
 792:	fe0916e3          	bnez	s2,77e <vprintf+0x216>
        printptr(fd, va_arg(ap, uint64));
 796:	8bea                	mv	s7,s10
      state = 0;
 798:	4981                	li	s3,0
 79a:	bd29                	j	5b4 <vprintf+0x4c>
        if((s = va_arg(ap, char*)) == 0)
 79c:	008b8993          	add	s3,s7,8
 7a0:	000bb903          	ld	s2,0(s7)
 7a4:	00090f63          	beqz	s2,7c2 <vprintf+0x25a>
        for(; *s; s++)
 7a8:	00094583          	lbu	a1,0(s2)
 7ac:	c195                	beqz	a1,7d0 <vprintf+0x268>
          putc(fd, *s);
 7ae:	855a                	mv	a0,s6
 7b0:	cf3ff0ef          	jal	4a2 <putc>
        for(; *s; s++)
 7b4:	0905                	add	s2,s2,1
 7b6:	00094583          	lbu	a1,0(s2)
 7ba:	f9f5                	bnez	a1,7ae <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 7bc:	8bce                	mv	s7,s3
      state = 0;
 7be:	4981                	li	s3,0
 7c0:	bbd5                	j	5b4 <vprintf+0x4c>
          s = "(null)";
 7c2:	00000917          	auipc	s2,0x0
 7c6:	24690913          	add	s2,s2,582 # a08 <malloc+0x138>
        for(; *s; s++)
 7ca:	02800593          	li	a1,40
 7ce:	b7c5                	j	7ae <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 7d0:	8bce                	mv	s7,s3
      state = 0;
 7d2:	4981                	li	s3,0
 7d4:	b3c5                	j	5b4 <vprintf+0x4c>
    }
  }
}
 7d6:	60e6                	ld	ra,88(sp)
 7d8:	6446                	ld	s0,80(sp)
 7da:	64a6                	ld	s1,72(sp)
 7dc:	6906                	ld	s2,64(sp)
 7de:	79e2                	ld	s3,56(sp)
 7e0:	7a42                	ld	s4,48(sp)
 7e2:	7aa2                	ld	s5,40(sp)
 7e4:	7b02                	ld	s6,32(sp)
 7e6:	6be2                	ld	s7,24(sp)
 7e8:	6c42                	ld	s8,16(sp)
 7ea:	6ca2                	ld	s9,8(sp)
 7ec:	6d02                	ld	s10,0(sp)
 7ee:	6125                	add	sp,sp,96
 7f0:	8082                	ret

00000000000007f2 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 7f2:	715d                	add	sp,sp,-80
 7f4:	ec06                	sd	ra,24(sp)
 7f6:	e822                	sd	s0,16(sp)
 7f8:	1000                	add	s0,sp,32
 7fa:	e010                	sd	a2,0(s0)
 7fc:	e414                	sd	a3,8(s0)
 7fe:	e818                	sd	a4,16(s0)
 800:	ec1c                	sd	a5,24(s0)
 802:	03043023          	sd	a6,32(s0)
 806:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 80a:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 80e:	8622                	mv	a2,s0
 810:	d59ff0ef          	jal	568 <vprintf>
}
 814:	60e2                	ld	ra,24(sp)
 816:	6442                	ld	s0,16(sp)
 818:	6161                	add	sp,sp,80
 81a:	8082                	ret

000000000000081c <printf>:

void
printf(const char *fmt, ...)
{
 81c:	711d                	add	sp,sp,-96
 81e:	ec06                	sd	ra,24(sp)
 820:	e822                	sd	s0,16(sp)
 822:	1000                	add	s0,sp,32
 824:	e40c                	sd	a1,8(s0)
 826:	e810                	sd	a2,16(s0)
 828:	ec14                	sd	a3,24(s0)
 82a:	f018                	sd	a4,32(s0)
 82c:	f41c                	sd	a5,40(s0)
 82e:	03043823          	sd	a6,48(s0)
 832:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 836:	00840613          	add	a2,s0,8
 83a:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 83e:	85aa                	mv	a1,a0
 840:	4505                	li	a0,1
 842:	d27ff0ef          	jal	568 <vprintf>
}
 846:	60e2                	ld	ra,24(sp)
 848:	6442                	ld	s0,16(sp)
 84a:	6125                	add	sp,sp,96
 84c:	8082                	ret

000000000000084e <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 84e:	1141                	add	sp,sp,-16
 850:	e422                	sd	s0,8(sp)
 852:	0800                	add	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 854:	ff050693          	add	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 858:	00000797          	auipc	a5,0x0
 85c:	7a87b783          	ld	a5,1960(a5) # 1000 <freep>
 860:	a02d                	j	88a <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 862:	4618                	lw	a4,8(a2)
 864:	9f2d                	addw	a4,a4,a1
 866:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 86a:	6398                	ld	a4,0(a5)
 86c:	6310                	ld	a2,0(a4)
 86e:	a83d                	j	8ac <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 870:	ff852703          	lw	a4,-8(a0)
 874:	9f31                	addw	a4,a4,a2
 876:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 878:	ff053683          	ld	a3,-16(a0)
 87c:	a091                	j	8c0 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 87e:	6398                	ld	a4,0(a5)
 880:	00e7e463          	bltu	a5,a4,888 <free+0x3a>
 884:	00e6ea63          	bltu	a3,a4,898 <free+0x4a>
{
 888:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 88a:	fed7fae3          	bgeu	a5,a3,87e <free+0x30>
 88e:	6398                	ld	a4,0(a5)
 890:	00e6e463          	bltu	a3,a4,898 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 894:	fee7eae3          	bltu	a5,a4,888 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 898:	ff852583          	lw	a1,-8(a0)
 89c:	6390                	ld	a2,0(a5)
 89e:	02059813          	sll	a6,a1,0x20
 8a2:	01c85713          	srl	a4,a6,0x1c
 8a6:	9736                	add	a4,a4,a3
 8a8:	fae60de3          	beq	a2,a4,862 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 8ac:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 8b0:	4790                	lw	a2,8(a5)
 8b2:	02061593          	sll	a1,a2,0x20
 8b6:	01c5d713          	srl	a4,a1,0x1c
 8ba:	973e                	add	a4,a4,a5
 8bc:	fae68ae3          	beq	a3,a4,870 <free+0x22>
    p->s.ptr = bp->s.ptr;
 8c0:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 8c2:	00000717          	auipc	a4,0x0
 8c6:	72f73f23          	sd	a5,1854(a4) # 1000 <freep>
}
 8ca:	6422                	ld	s0,8(sp)
 8cc:	0141                	add	sp,sp,16
 8ce:	8082                	ret

00000000000008d0 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 8d0:	7139                	add	sp,sp,-64
 8d2:	fc06                	sd	ra,56(sp)
 8d4:	f822                	sd	s0,48(sp)
 8d6:	f426                	sd	s1,40(sp)
 8d8:	f04a                	sd	s2,32(sp)
 8da:	ec4e                	sd	s3,24(sp)
 8dc:	e852                	sd	s4,16(sp)
 8de:	e456                	sd	s5,8(sp)
 8e0:	e05a                	sd	s6,0(sp)
 8e2:	0080                	add	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 8e4:	02051493          	sll	s1,a0,0x20
 8e8:	9081                	srl	s1,s1,0x20
 8ea:	04bd                	add	s1,s1,15
 8ec:	8091                	srl	s1,s1,0x4
 8ee:	0014899b          	addw	s3,s1,1
 8f2:	0485                	add	s1,s1,1
  if((prevp = freep) == 0){
 8f4:	00000517          	auipc	a0,0x0
 8f8:	70c53503          	ld	a0,1804(a0) # 1000 <freep>
 8fc:	c515                	beqz	a0,928 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 8fe:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 900:	4798                	lw	a4,8(a5)
 902:	02977f63          	bgeu	a4,s1,940 <malloc+0x70>
  if(nu < 4096)
 906:	8a4e                	mv	s4,s3
 908:	0009871b          	sext.w	a4,s3
 90c:	6685                	lui	a3,0x1
 90e:	00d77363          	bgeu	a4,a3,914 <malloc+0x44>
 912:	6a05                	lui	s4,0x1
 914:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 918:	004a1a1b          	sllw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 91c:	00000917          	auipc	s2,0x0
 920:	6e490913          	add	s2,s2,1764 # 1000 <freep>
  if(p == (char*)-1)
 924:	5afd                	li	s5,-1
 926:	a885                	j	996 <malloc+0xc6>
    base.s.ptr = freep = prevp = &base;
 928:	00000797          	auipc	a5,0x0
 92c:	70078793          	add	a5,a5,1792 # 1028 <base>
 930:	00000717          	auipc	a4,0x0
 934:	6cf73823          	sd	a5,1744(a4) # 1000 <freep>
 938:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 93a:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 93e:	b7e1                	j	906 <malloc+0x36>
      if(p->s.size == nunits)
 940:	02e48c63          	beq	s1,a4,978 <malloc+0xa8>
        p->s.size -= nunits;
 944:	4137073b          	subw	a4,a4,s3
 948:	c798                	sw	a4,8(a5)
        p += p->s.size;
 94a:	02071693          	sll	a3,a4,0x20
 94e:	01c6d713          	srl	a4,a3,0x1c
 952:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 954:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 958:	00000717          	auipc	a4,0x0
 95c:	6aa73423          	sd	a0,1704(a4) # 1000 <freep>
      return (void*)(p + 1);
 960:	01078513          	add	a0,a5,16
      if((p = morecore(nunits)) == 0)
        return 0;
  }
}
 964:	70e2                	ld	ra,56(sp)
 966:	7442                	ld	s0,48(sp)
 968:	74a2                	ld	s1,40(sp)
 96a:	7902                	ld	s2,32(sp)
 96c:	69e2                	ld	s3,24(sp)
 96e:	6a42                	ld	s4,16(sp)
 970:	6aa2                	ld	s5,8(sp)
 972:	6b02                	ld	s6,0(sp)
 974:	6121                	add	sp,sp,64
 976:	8082                	ret
        prevp->s.ptr = p->s.ptr;
 978:	6398                	ld	a4,0(a5)
 97a:	e118                	sd	a4,0(a0)
 97c:	bff1                	j	958 <malloc+0x88>
  hp->s.size = nu;
 97e:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 982:	0541                	add	a0,a0,16
 984:	ecbff0ef          	jal	84e <free>
  return freep;
 988:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 98c:	dd61                	beqz	a0,964 <malloc+0x94>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 98e:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 990:	4798                	lw	a4,8(a5)
 992:	fa9777e3          	bgeu	a4,s1,940 <malloc+0x70>
    if(p == freep)
 996:	00093703          	ld	a4,0(s2)
 99a:	853e                	mv	a0,a5
 99c:	fef719e3          	bne	a4,a5,98e <malloc+0xbe>
  p = sbrk(nu * sizeof(Header));
 9a0:	8552                	mv	a0,s4
 9a2:	ad1ff0ef          	jal	472 <sbrk>
  if(p == (char*)-1)
 9a6:	fd551ce3          	bne	a0,s5,97e <malloc+0xae>
        return 0;
 9aa:	4501                	li	a0,0
 9ac:	bf65                	j	964 <malloc+0x94>
