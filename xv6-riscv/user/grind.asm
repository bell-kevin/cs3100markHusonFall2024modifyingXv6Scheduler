
user/_grind:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <do_rand>:
#include "kernel/riscv.h"

// from FreeBSD.
int
do_rand(unsigned long *ctx)
{
       0:	1141                	add	sp,sp,-16
       2:	e422                	sd	s0,8(sp)
       4:	0800                	add	s0,sp,16
 * October 1988, p. 1195.
 */
    long hi, lo, x;

    /* Transform to [1, 0x7ffffffe] range. */
    x = (*ctx % 0x7ffffffe) + 1;
       6:	611c                	ld	a5,0(a0)
       8:	80000737          	lui	a4,0x80000
       c:	ffe74713          	xor	a4,a4,-2
      10:	02e7f7b3          	remu	a5,a5,a4
      14:	0785                	add	a5,a5,1
    hi = x / 127773;
    lo = x % 127773;
      16:	66fd                	lui	a3,0x1f
      18:	31d68693          	add	a3,a3,797 # 1f31d <base+0x1cefd>
      1c:	02d7e733          	rem	a4,a5,a3
    x = 16807 * lo - 2836 * hi;
      20:	6611                	lui	a2,0x4
      22:	1a760613          	add	a2,a2,423 # 41a7 <base+0x1d87>
      26:	02c70733          	mul	a4,a4,a2
    hi = x / 127773;
      2a:	02d7c7b3          	div	a5,a5,a3
    x = 16807 * lo - 2836 * hi;
      2e:	76fd                	lui	a3,0xfffff
      30:	4ec68693          	add	a3,a3,1260 # fffffffffffff4ec <base+0xffffffffffffd0cc>
      34:	02d787b3          	mul	a5,a5,a3
      38:	97ba                	add	a5,a5,a4
    if (x < 0)
      3a:	0007c963          	bltz	a5,4c <do_rand+0x4c>
        x += 0x7fffffff;
    /* Transform to [0, 0x7ffffffd] range. */
    x--;
      3e:	17fd                	add	a5,a5,-1
    *ctx = x;
      40:	e11c                	sd	a5,0(a0)
    return (x);
}
      42:	0007851b          	sext.w	a0,a5
      46:	6422                	ld	s0,8(sp)
      48:	0141                	add	sp,sp,16
      4a:	8082                	ret
        x += 0x7fffffff;
      4c:	80000737          	lui	a4,0x80000
      50:	fff74713          	not	a4,a4
      54:	97ba                	add	a5,a5,a4
      56:	b7e5                	j	3e <do_rand+0x3e>

0000000000000058 <rand>:

unsigned long rand_next = 1;

int
rand(void)
{
      58:	1141                	add	sp,sp,-16
      5a:	e406                	sd	ra,8(sp)
      5c:	e022                	sd	s0,0(sp)
      5e:	0800                	add	s0,sp,16
    return (do_rand(&rand_next));
      60:	00002517          	auipc	a0,0x2
      64:	fa050513          	add	a0,a0,-96 # 2000 <rand_next>
      68:	f99ff0ef          	jal	0 <do_rand>
}
      6c:	60a2                	ld	ra,8(sp)
      6e:	6402                	ld	s0,0(sp)
      70:	0141                	add	sp,sp,16
      72:	8082                	ret

0000000000000074 <go>:

void
go(int which_child)
{
      74:	7119                	add	sp,sp,-128
      76:	fc86                	sd	ra,120(sp)
      78:	f8a2                	sd	s0,112(sp)
      7a:	f4a6                	sd	s1,104(sp)
      7c:	f0ca                	sd	s2,96(sp)
      7e:	ecce                	sd	s3,88(sp)
      80:	e8d2                	sd	s4,80(sp)
      82:	e4d6                	sd	s5,72(sp)
      84:	e0da                	sd	s6,64(sp)
      86:	fc5e                	sd	s7,56(sp)
      88:	0100                	add	s0,sp,128
      8a:	84aa                	mv	s1,a0
  int fd = -1;
  static char buf[999];
  char *break0 = sbrk(0);
      8c:	4501                	li	a0,0
      8e:	3e5000ef          	jal	c72 <sbrk>
      92:	8aaa                	mv	s5,a0
  uint64 iters = 0;

  mkdir("grindir");
      94:	00001517          	auipc	a0,0x1
      98:	11c50513          	add	a0,a0,284 # 11b0 <malloc+0xe0>
      9c:	3b7000ef          	jal	c52 <mkdir>
  if(chdir("grindir") != 0){
      a0:	00001517          	auipc	a0,0x1
      a4:	11050513          	add	a0,a0,272 # 11b0 <malloc+0xe0>
      a8:	3b3000ef          	jal	c5a <chdir>
      ac:	c911                	beqz	a0,c0 <go+0x4c>
    printf("grind: chdir grindir failed\n");
      ae:	00001517          	auipc	a0,0x1
      b2:	10a50513          	add	a0,a0,266 # 11b8 <malloc+0xe8>
      b6:	767000ef          	jal	101c <printf>
    exit(1);
      ba:	4505                	li	a0,1
      bc:	32f000ef          	jal	bea <exit>
  }
  chdir("/");
      c0:	00001517          	auipc	a0,0x1
      c4:	11850513          	add	a0,a0,280 # 11d8 <malloc+0x108>
      c8:	393000ef          	jal	c5a <chdir>
      cc:	00001997          	auipc	s3,0x1
      d0:	11c98993          	add	s3,s3,284 # 11e8 <malloc+0x118>
      d4:	c489                	beqz	s1,de <go+0x6a>
      d6:	00001997          	auipc	s3,0x1
      da:	10a98993          	add	s3,s3,266 # 11e0 <malloc+0x110>
  uint64 iters = 0;
      de:	4481                	li	s1,0
  int fd = -1;
      e0:	5a7d                	li	s4,-1
      e2:	00001917          	auipc	s2,0x1
      e6:	3b690913          	add	s2,s2,950 # 1498 <malloc+0x3c8>
      ea:	a819                	j	100 <go+0x8c>
    iters++;
    if((iters % 500) == 0)
      write(1, which_child?"B":"A", 1);
    int what = rand() % 23;
    if(what == 1){
      close(open("grindir/../a", O_CREATE|O_RDWR));
      ec:	20200593          	li	a1,514
      f0:	00001517          	auipc	a0,0x1
      f4:	10050513          	add	a0,a0,256 # 11f0 <malloc+0x120>
      f8:	333000ef          	jal	c2a <open>
      fc:	317000ef          	jal	c12 <close>
    iters++;
     100:	0485                	add	s1,s1,1
    if((iters % 500) == 0)
     102:	1f400793          	li	a5,500
     106:	02f4f7b3          	remu	a5,s1,a5
     10a:	e791                	bnez	a5,116 <go+0xa2>
      write(1, which_child?"B":"A", 1);
     10c:	4605                	li	a2,1
     10e:	85ce                	mv	a1,s3
     110:	4505                	li	a0,1
     112:	2f9000ef          	jal	c0a <write>
    int what = rand() % 23;
     116:	f43ff0ef          	jal	58 <rand>
     11a:	47dd                	li	a5,23
     11c:	02f5653b          	remw	a0,a0,a5
    if(what == 1){
     120:	4785                	li	a5,1
     122:	fcf505e3          	beq	a0,a5,ec <go+0x78>
    } else if(what == 2){
     126:	47d9                	li	a5,22
     128:	fca7ece3          	bltu	a5,a0,100 <go+0x8c>
     12c:	050a                	sll	a0,a0,0x2
     12e:	954a                	add	a0,a0,s2
     130:	411c                	lw	a5,0(a0)
     132:	97ca                	add	a5,a5,s2
     134:	8782                	jr	a5
      close(open("grindir/../grindir/../b", O_CREATE|O_RDWR));
     136:	20200593          	li	a1,514
     13a:	00001517          	auipc	a0,0x1
     13e:	0c650513          	add	a0,a0,198 # 1200 <malloc+0x130>
     142:	2e9000ef          	jal	c2a <open>
     146:	2cd000ef          	jal	c12 <close>
     14a:	bf5d                	j	100 <go+0x8c>
    } else if(what == 3){
      unlink("grindir/../a");
     14c:	00001517          	auipc	a0,0x1
     150:	0a450513          	add	a0,a0,164 # 11f0 <malloc+0x120>
     154:	2e7000ef          	jal	c3a <unlink>
     158:	b765                	j	100 <go+0x8c>
    } else if(what == 4){
      if(chdir("grindir") != 0){
     15a:	00001517          	auipc	a0,0x1
     15e:	05650513          	add	a0,a0,86 # 11b0 <malloc+0xe0>
     162:	2f9000ef          	jal	c5a <chdir>
     166:	ed11                	bnez	a0,182 <go+0x10e>
        printf("grind: chdir grindir failed\n");
        exit(1);
      }
      unlink("../b");
     168:	00001517          	auipc	a0,0x1
     16c:	0b050513          	add	a0,a0,176 # 1218 <malloc+0x148>
     170:	2cb000ef          	jal	c3a <unlink>
      chdir("/");
     174:	00001517          	auipc	a0,0x1
     178:	06450513          	add	a0,a0,100 # 11d8 <malloc+0x108>
     17c:	2df000ef          	jal	c5a <chdir>
     180:	b741                	j	100 <go+0x8c>
        printf("grind: chdir grindir failed\n");
     182:	00001517          	auipc	a0,0x1
     186:	03650513          	add	a0,a0,54 # 11b8 <malloc+0xe8>
     18a:	693000ef          	jal	101c <printf>
        exit(1);
     18e:	4505                	li	a0,1
     190:	25b000ef          	jal	bea <exit>
    } else if(what == 5){
      close(fd);
     194:	8552                	mv	a0,s4
     196:	27d000ef          	jal	c12 <close>
      fd = open("/grindir/../a", O_CREATE|O_RDWR);
     19a:	20200593          	li	a1,514
     19e:	00001517          	auipc	a0,0x1
     1a2:	08250513          	add	a0,a0,130 # 1220 <malloc+0x150>
     1a6:	285000ef          	jal	c2a <open>
     1aa:	8a2a                	mv	s4,a0
     1ac:	bf91                	j	100 <go+0x8c>
    } else if(what == 6){
      close(fd);
     1ae:	8552                	mv	a0,s4
     1b0:	263000ef          	jal	c12 <close>
      fd = open("/./grindir/./../b", O_CREATE|O_RDWR);
     1b4:	20200593          	li	a1,514
     1b8:	00001517          	auipc	a0,0x1
     1bc:	07850513          	add	a0,a0,120 # 1230 <malloc+0x160>
     1c0:	26b000ef          	jal	c2a <open>
     1c4:	8a2a                	mv	s4,a0
     1c6:	bf2d                	j	100 <go+0x8c>
    } else if(what == 7){
      write(fd, buf, sizeof(buf));
     1c8:	3e700613          	li	a2,999
     1cc:	00002597          	auipc	a1,0x2
     1d0:	e5458593          	add	a1,a1,-428 # 2020 <buf.0>
     1d4:	8552                	mv	a0,s4
     1d6:	235000ef          	jal	c0a <write>
     1da:	b71d                	j	100 <go+0x8c>
    } else if(what == 8){
      read(fd, buf, sizeof(buf));
     1dc:	3e700613          	li	a2,999
     1e0:	00002597          	auipc	a1,0x2
     1e4:	e4058593          	add	a1,a1,-448 # 2020 <buf.0>
     1e8:	8552                	mv	a0,s4
     1ea:	219000ef          	jal	c02 <read>
     1ee:	bf09                	j	100 <go+0x8c>
    } else if(what == 9){
      mkdir("grindir/../a");
     1f0:	00001517          	auipc	a0,0x1
     1f4:	00050513          	mv	a0,a0
     1f8:	25b000ef          	jal	c52 <mkdir>
      close(open("a/../a/./a", O_CREATE|O_RDWR));
     1fc:	20200593          	li	a1,514
     200:	00001517          	auipc	a0,0x1
     204:	04850513          	add	a0,a0,72 # 1248 <malloc+0x178>
     208:	223000ef          	jal	c2a <open>
     20c:	207000ef          	jal	c12 <close>
      unlink("a/a");
     210:	00001517          	auipc	a0,0x1
     214:	04850513          	add	a0,a0,72 # 1258 <malloc+0x188>
     218:	223000ef          	jal	c3a <unlink>
     21c:	b5d5                	j	100 <go+0x8c>
    } else if(what == 10){
      mkdir("/../b");
     21e:	00001517          	auipc	a0,0x1
     222:	04250513          	add	a0,a0,66 # 1260 <malloc+0x190>
     226:	22d000ef          	jal	c52 <mkdir>
      close(open("grindir/../b/b", O_CREATE|O_RDWR));
     22a:	20200593          	li	a1,514
     22e:	00001517          	auipc	a0,0x1
     232:	03a50513          	add	a0,a0,58 # 1268 <malloc+0x198>
     236:	1f5000ef          	jal	c2a <open>
     23a:	1d9000ef          	jal	c12 <close>
      unlink("b/b");
     23e:	00001517          	auipc	a0,0x1
     242:	03a50513          	add	a0,a0,58 # 1278 <malloc+0x1a8>
     246:	1f5000ef          	jal	c3a <unlink>
     24a:	bd5d                	j	100 <go+0x8c>
    } else if(what == 11){
      unlink("b");
     24c:	00001517          	auipc	a0,0x1
     250:	ff450513          	add	a0,a0,-12 # 1240 <malloc+0x170>
     254:	1e7000ef          	jal	c3a <unlink>
      link("../grindir/./../a", "../b");
     258:	00001597          	auipc	a1,0x1
     25c:	fc058593          	add	a1,a1,-64 # 1218 <malloc+0x148>
     260:	00001517          	auipc	a0,0x1
     264:	02050513          	add	a0,a0,32 # 1280 <malloc+0x1b0>
     268:	1e3000ef          	jal	c4a <link>
     26c:	bd51                	j	100 <go+0x8c>
    } else if(what == 12){
      unlink("../grindir/../a");
     26e:	00001517          	auipc	a0,0x1
     272:	02a50513          	add	a0,a0,42 # 1298 <malloc+0x1c8>
     276:	1c5000ef          	jal	c3a <unlink>
      link(".././b", "/grindir/../a");
     27a:	00001597          	auipc	a1,0x1
     27e:	fa658593          	add	a1,a1,-90 # 1220 <malloc+0x150>
     282:	00001517          	auipc	a0,0x1
     286:	02650513          	add	a0,a0,38 # 12a8 <malloc+0x1d8>
     28a:	1c1000ef          	jal	c4a <link>
     28e:	bd8d                	j	100 <go+0x8c>
    } else if(what == 13){
      int pid = fork();
     290:	153000ef          	jal	be2 <fork>
      if(pid == 0){
     294:	c519                	beqz	a0,2a2 <go+0x22e>
        exit(0);
      } else if(pid < 0){
     296:	00054863          	bltz	a0,2a6 <go+0x232>
        printf("grind: fork failed\n");
        exit(1);
      }
      wait(0);
     29a:	4501                	li	a0,0
     29c:	157000ef          	jal	bf2 <wait>
     2a0:	b585                	j	100 <go+0x8c>
        exit(0);
     2a2:	149000ef          	jal	bea <exit>
        printf("grind: fork failed\n");
     2a6:	00001517          	auipc	a0,0x1
     2aa:	00a50513          	add	a0,a0,10 # 12b0 <malloc+0x1e0>
     2ae:	56f000ef          	jal	101c <printf>
        exit(1);
     2b2:	4505                	li	a0,1
     2b4:	137000ef          	jal	bea <exit>
    } else if(what == 14){
      int pid = fork();
     2b8:	12b000ef          	jal	be2 <fork>
      if(pid == 0){
     2bc:	c519                	beqz	a0,2ca <go+0x256>
        fork();
        fork();
        exit(0);
      } else if(pid < 0){
     2be:	00054d63          	bltz	a0,2d8 <go+0x264>
        printf("grind: fork failed\n");
        exit(1);
      }
      wait(0);
     2c2:	4501                	li	a0,0
     2c4:	12f000ef          	jal	bf2 <wait>
     2c8:	bd25                	j	100 <go+0x8c>
        fork();
     2ca:	119000ef          	jal	be2 <fork>
        fork();
     2ce:	115000ef          	jal	be2 <fork>
        exit(0);
     2d2:	4501                	li	a0,0
     2d4:	117000ef          	jal	bea <exit>
        printf("grind: fork failed\n");
     2d8:	00001517          	auipc	a0,0x1
     2dc:	fd850513          	add	a0,a0,-40 # 12b0 <malloc+0x1e0>
     2e0:	53d000ef          	jal	101c <printf>
        exit(1);
     2e4:	4505                	li	a0,1
     2e6:	105000ef          	jal	bea <exit>
    } else if(what == 15){
      sbrk(6011);
     2ea:	6505                	lui	a0,0x1
     2ec:	77b50513          	add	a0,a0,1915 # 177b <digits+0x27b>
     2f0:	183000ef          	jal	c72 <sbrk>
     2f4:	b531                	j	100 <go+0x8c>
    } else if(what == 16){
      if(sbrk(0) > break0)
     2f6:	4501                	li	a0,0
     2f8:	17b000ef          	jal	c72 <sbrk>
     2fc:	e0aaf2e3          	bgeu	s5,a0,100 <go+0x8c>
        sbrk(-(sbrk(0) - break0));
     300:	4501                	li	a0,0
     302:	171000ef          	jal	c72 <sbrk>
     306:	40aa853b          	subw	a0,s5,a0
     30a:	169000ef          	jal	c72 <sbrk>
     30e:	bbcd                	j	100 <go+0x8c>
    } else if(what == 17){
      int pid = fork();
     310:	0d3000ef          	jal	be2 <fork>
     314:	8b2a                	mv	s6,a0
      if(pid == 0){
     316:	c10d                	beqz	a0,338 <go+0x2c4>
        close(open("a", O_CREATE|O_RDWR));
        exit(0);
      } else if(pid < 0){
     318:	02054d63          	bltz	a0,352 <go+0x2de>
        printf("grind: fork failed\n");
        exit(1);
      }
      if(chdir("../grindir/..") != 0){
     31c:	00001517          	auipc	a0,0x1
     320:	fac50513          	add	a0,a0,-84 # 12c8 <malloc+0x1f8>
     324:	137000ef          	jal	c5a <chdir>
     328:	ed15                	bnez	a0,364 <go+0x2f0>
        printf("grind: chdir failed\n");
        exit(1);
      }
      kill(pid);
     32a:	855a                	mv	a0,s6
     32c:	0ef000ef          	jal	c1a <kill>
      wait(0);
     330:	4501                	li	a0,0
     332:	0c1000ef          	jal	bf2 <wait>
     336:	b3e9                	j	100 <go+0x8c>
        close(open("a", O_CREATE|O_RDWR));
     338:	20200593          	li	a1,514
     33c:	00001517          	auipc	a0,0x1
     340:	f5450513          	add	a0,a0,-172 # 1290 <malloc+0x1c0>
     344:	0e7000ef          	jal	c2a <open>
     348:	0cb000ef          	jal	c12 <close>
        exit(0);
     34c:	4501                	li	a0,0
     34e:	09d000ef          	jal	bea <exit>
        printf("grind: fork failed\n");
     352:	00001517          	auipc	a0,0x1
     356:	f5e50513          	add	a0,a0,-162 # 12b0 <malloc+0x1e0>
     35a:	4c3000ef          	jal	101c <printf>
        exit(1);
     35e:	4505                	li	a0,1
     360:	08b000ef          	jal	bea <exit>
        printf("grind: chdir failed\n");
     364:	00001517          	auipc	a0,0x1
     368:	f7450513          	add	a0,a0,-140 # 12d8 <malloc+0x208>
     36c:	4b1000ef          	jal	101c <printf>
        exit(1);
     370:	4505                	li	a0,1
     372:	079000ef          	jal	bea <exit>
    } else if(what == 18){
      int pid = fork();
     376:	06d000ef          	jal	be2 <fork>
      if(pid == 0){
     37a:	c519                	beqz	a0,388 <go+0x314>
        kill(getpid());
        exit(0);
      } else if(pid < 0){
     37c:	00054d63          	bltz	a0,396 <go+0x322>
        printf("grind: fork failed\n");
        exit(1);
      }
      wait(0);
     380:	4501                	li	a0,0
     382:	071000ef          	jal	bf2 <wait>
     386:	bbad                	j	100 <go+0x8c>
        kill(getpid());
     388:	0e3000ef          	jal	c6a <getpid>
     38c:	08f000ef          	jal	c1a <kill>
        exit(0);
     390:	4501                	li	a0,0
     392:	059000ef          	jal	bea <exit>
        printf("grind: fork failed\n");
     396:	00001517          	auipc	a0,0x1
     39a:	f1a50513          	add	a0,a0,-230 # 12b0 <malloc+0x1e0>
     39e:	47f000ef          	jal	101c <printf>
        exit(1);
     3a2:	4505                	li	a0,1
     3a4:	047000ef          	jal	bea <exit>
    } else if(what == 19){
      int fds[2];
      if(pipe(fds) < 0){
     3a8:	f9840513          	add	a0,s0,-104
     3ac:	04f000ef          	jal	bfa <pipe>
     3b0:	02054363          	bltz	a0,3d6 <go+0x362>
        printf("grind: pipe failed\n");
        exit(1);
      }
      int pid = fork();
     3b4:	02f000ef          	jal	be2 <fork>
      if(pid == 0){
     3b8:	c905                	beqz	a0,3e8 <go+0x374>
          printf("grind: pipe write failed\n");
        char c;
        if(read(fds[0], &c, 1) != 1)
          printf("grind: pipe read failed\n");
        exit(0);
      } else if(pid < 0){
     3ba:	08054263          	bltz	a0,43e <go+0x3ca>
        printf("grind: fork failed\n");
        exit(1);
      }
      close(fds[0]);
     3be:	f9842503          	lw	a0,-104(s0)
     3c2:	051000ef          	jal	c12 <close>
      close(fds[1]);
     3c6:	f9c42503          	lw	a0,-100(s0)
     3ca:	049000ef          	jal	c12 <close>
      wait(0);
     3ce:	4501                	li	a0,0
     3d0:	023000ef          	jal	bf2 <wait>
     3d4:	b335                	j	100 <go+0x8c>
        printf("grind: pipe failed\n");
     3d6:	00001517          	auipc	a0,0x1
     3da:	f1a50513          	add	a0,a0,-230 # 12f0 <malloc+0x220>
     3de:	43f000ef          	jal	101c <printf>
        exit(1);
     3e2:	4505                	li	a0,1
     3e4:	007000ef          	jal	bea <exit>
        fork();
     3e8:	7fa000ef          	jal	be2 <fork>
        fork();
     3ec:	7f6000ef          	jal	be2 <fork>
        if(write(fds[1], "x", 1) != 1)
     3f0:	4605                	li	a2,1
     3f2:	00001597          	auipc	a1,0x1
     3f6:	f1658593          	add	a1,a1,-234 # 1308 <malloc+0x238>
     3fa:	f9c42503          	lw	a0,-100(s0)
     3fe:	00d000ef          	jal	c0a <write>
     402:	4785                	li	a5,1
     404:	00f51f63          	bne	a0,a5,422 <go+0x3ae>
        if(read(fds[0], &c, 1) != 1)
     408:	4605                	li	a2,1
     40a:	f9040593          	add	a1,s0,-112
     40e:	f9842503          	lw	a0,-104(s0)
     412:	7f0000ef          	jal	c02 <read>
     416:	4785                	li	a5,1
     418:	00f51c63          	bne	a0,a5,430 <go+0x3bc>
        exit(0);
     41c:	4501                	li	a0,0
     41e:	7cc000ef          	jal	bea <exit>
          printf("grind: pipe write failed\n");
     422:	00001517          	auipc	a0,0x1
     426:	eee50513          	add	a0,a0,-274 # 1310 <malloc+0x240>
     42a:	3f3000ef          	jal	101c <printf>
     42e:	bfe9                	j	408 <go+0x394>
          printf("grind: pipe read failed\n");
     430:	00001517          	auipc	a0,0x1
     434:	f0050513          	add	a0,a0,-256 # 1330 <malloc+0x260>
     438:	3e5000ef          	jal	101c <printf>
     43c:	b7c5                	j	41c <go+0x3a8>
        printf("grind: fork failed\n");
     43e:	00001517          	auipc	a0,0x1
     442:	e7250513          	add	a0,a0,-398 # 12b0 <malloc+0x1e0>
     446:	3d7000ef          	jal	101c <printf>
        exit(1);
     44a:	4505                	li	a0,1
     44c:	79e000ef          	jal	bea <exit>
    } else if(what == 20){
      int pid = fork();
     450:	792000ef          	jal	be2 <fork>
      if(pid == 0){
     454:	c519                	beqz	a0,462 <go+0x3ee>
        chdir("a");
        unlink("../a");
        fd = open("x", O_CREATE|O_RDWR);
        unlink("x");
        exit(0);
      } else if(pid < 0){
     456:	04054f63          	bltz	a0,4b4 <go+0x440>
        printf("grind: fork failed\n");
        exit(1);
      }
      wait(0);
     45a:	4501                	li	a0,0
     45c:	796000ef          	jal	bf2 <wait>
     460:	b145                	j	100 <go+0x8c>
        unlink("a");
     462:	00001517          	auipc	a0,0x1
     466:	e2e50513          	add	a0,a0,-466 # 1290 <malloc+0x1c0>
     46a:	7d0000ef          	jal	c3a <unlink>
        mkdir("a");
     46e:	00001517          	auipc	a0,0x1
     472:	e2250513          	add	a0,a0,-478 # 1290 <malloc+0x1c0>
     476:	7dc000ef          	jal	c52 <mkdir>
        chdir("a");
     47a:	00001517          	auipc	a0,0x1
     47e:	e1650513          	add	a0,a0,-490 # 1290 <malloc+0x1c0>
     482:	7d8000ef          	jal	c5a <chdir>
        unlink("../a");
     486:	00001517          	auipc	a0,0x1
     48a:	d7250513          	add	a0,a0,-654 # 11f8 <malloc+0x128>
     48e:	7ac000ef          	jal	c3a <unlink>
        fd = open("x", O_CREATE|O_RDWR);
     492:	20200593          	li	a1,514
     496:	00001517          	auipc	a0,0x1
     49a:	e7250513          	add	a0,a0,-398 # 1308 <malloc+0x238>
     49e:	78c000ef          	jal	c2a <open>
        unlink("x");
     4a2:	00001517          	auipc	a0,0x1
     4a6:	e6650513          	add	a0,a0,-410 # 1308 <malloc+0x238>
     4aa:	790000ef          	jal	c3a <unlink>
        exit(0);
     4ae:	4501                	li	a0,0
     4b0:	73a000ef          	jal	bea <exit>
        printf("grind: fork failed\n");
     4b4:	00001517          	auipc	a0,0x1
     4b8:	dfc50513          	add	a0,a0,-516 # 12b0 <malloc+0x1e0>
     4bc:	361000ef          	jal	101c <printf>
        exit(1);
     4c0:	4505                	li	a0,1
     4c2:	728000ef          	jal	bea <exit>
    } else if(what == 21){
      unlink("c");
     4c6:	00001517          	auipc	a0,0x1
     4ca:	e8a50513          	add	a0,a0,-374 # 1350 <malloc+0x280>
     4ce:	76c000ef          	jal	c3a <unlink>
      // should always succeed. check that there are free i-nodes,
      // file descriptors, blocks.
      int fd1 = open("c", O_CREATE|O_RDWR);
     4d2:	20200593          	li	a1,514
     4d6:	00001517          	auipc	a0,0x1
     4da:	e7a50513          	add	a0,a0,-390 # 1350 <malloc+0x280>
     4de:	74c000ef          	jal	c2a <open>
     4e2:	8b2a                	mv	s6,a0
      if(fd1 < 0){
     4e4:	04054763          	bltz	a0,532 <go+0x4be>
        printf("grind: create c failed\n");
        exit(1);
      }
      if(write(fd1, "x", 1) != 1){
     4e8:	4605                	li	a2,1
     4ea:	00001597          	auipc	a1,0x1
     4ee:	e1e58593          	add	a1,a1,-482 # 1308 <malloc+0x238>
     4f2:	718000ef          	jal	c0a <write>
     4f6:	4785                	li	a5,1
     4f8:	04f51663          	bne	a0,a5,544 <go+0x4d0>
        printf("grind: write c failed\n");
        exit(1);
      }
      struct stat st;
      if(fstat(fd1, &st) != 0){
     4fc:	f9840593          	add	a1,s0,-104
     500:	855a                	mv	a0,s6
     502:	740000ef          	jal	c42 <fstat>
     506:	e921                	bnez	a0,556 <go+0x4e2>
        printf("grind: fstat failed\n");
        exit(1);
      }
      if(st.size != 1){
     508:	fa843583          	ld	a1,-88(s0)
     50c:	4785                	li	a5,1
     50e:	04f59d63          	bne	a1,a5,568 <go+0x4f4>
        printf("grind: fstat reports wrong size %d\n", (int)st.size);
        exit(1);
      }
      if(st.ino > 200){
     512:	f9c42583          	lw	a1,-100(s0)
     516:	0c800793          	li	a5,200
     51a:	06b7e163          	bltu	a5,a1,57c <go+0x508>
        printf("grind: fstat reports crazy i-number %d\n", st.ino);
        exit(1);
      }
      close(fd1);
     51e:	855a                	mv	a0,s6
     520:	6f2000ef          	jal	c12 <close>
      unlink("c");
     524:	00001517          	auipc	a0,0x1
     528:	e2c50513          	add	a0,a0,-468 # 1350 <malloc+0x280>
     52c:	70e000ef          	jal	c3a <unlink>
     530:	bec1                	j	100 <go+0x8c>
        printf("grind: create c failed\n");
     532:	00001517          	auipc	a0,0x1
     536:	e2650513          	add	a0,a0,-474 # 1358 <malloc+0x288>
     53a:	2e3000ef          	jal	101c <printf>
        exit(1);
     53e:	4505                	li	a0,1
     540:	6aa000ef          	jal	bea <exit>
        printf("grind: write c failed\n");
     544:	00001517          	auipc	a0,0x1
     548:	e2c50513          	add	a0,a0,-468 # 1370 <malloc+0x2a0>
     54c:	2d1000ef          	jal	101c <printf>
        exit(1);
     550:	4505                	li	a0,1
     552:	698000ef          	jal	bea <exit>
        printf("grind: fstat failed\n");
     556:	00001517          	auipc	a0,0x1
     55a:	e3250513          	add	a0,a0,-462 # 1388 <malloc+0x2b8>
     55e:	2bf000ef          	jal	101c <printf>
        exit(1);
     562:	4505                	li	a0,1
     564:	686000ef          	jal	bea <exit>
        printf("grind: fstat reports wrong size %d\n", (int)st.size);
     568:	2581                	sext.w	a1,a1
     56a:	00001517          	auipc	a0,0x1
     56e:	e3650513          	add	a0,a0,-458 # 13a0 <malloc+0x2d0>
     572:	2ab000ef          	jal	101c <printf>
        exit(1);
     576:	4505                	li	a0,1
     578:	672000ef          	jal	bea <exit>
        printf("grind: fstat reports crazy i-number %d\n", st.ino);
     57c:	00001517          	auipc	a0,0x1
     580:	e4c50513          	add	a0,a0,-436 # 13c8 <malloc+0x2f8>
     584:	299000ef          	jal	101c <printf>
        exit(1);
     588:	4505                	li	a0,1
     58a:	660000ef          	jal	bea <exit>
    } else if(what == 22){
      // echo hi | cat
      int aa[2], bb[2];
      if(pipe(aa) < 0){
     58e:	f8840513          	add	a0,s0,-120
     592:	668000ef          	jal	bfa <pipe>
     596:	0a054563          	bltz	a0,640 <go+0x5cc>
        fprintf(2, "grind: pipe failed\n");
        exit(1);
      }
      if(pipe(bb) < 0){
     59a:	f9040513          	add	a0,s0,-112
     59e:	65c000ef          	jal	bfa <pipe>
     5a2:	0a054963          	bltz	a0,654 <go+0x5e0>
        fprintf(2, "grind: pipe failed\n");
        exit(1);
      }
      int pid1 = fork();
     5a6:	63c000ef          	jal	be2 <fork>
      if(pid1 == 0){
     5aa:	cd5d                	beqz	a0,668 <go+0x5f4>
        close(aa[1]);
        char *args[3] = { "echo", "hi", 0 };
        exec("grindir/../echo", args);
        fprintf(2, "grind: echo: not found\n");
        exit(2);
      } else if(pid1 < 0){
     5ac:	14054263          	bltz	a0,6f0 <go+0x67c>
        fprintf(2, "grind: fork failed\n");
        exit(3);
      }
      int pid2 = fork();
     5b0:	632000ef          	jal	be2 <fork>
      if(pid2 == 0){
     5b4:	14050863          	beqz	a0,704 <go+0x690>
        close(bb[1]);
        char *args[2] = { "cat", 0 };
        exec("/cat", args);
        fprintf(2, "grind: cat: not found\n");
        exit(6);
      } else if(pid2 < 0){
     5b8:	1e054663          	bltz	a0,7a4 <go+0x730>
        fprintf(2, "grind: fork failed\n");
        exit(7);
      }
      close(aa[0]);
     5bc:	f8842503          	lw	a0,-120(s0)
     5c0:	652000ef          	jal	c12 <close>
      close(aa[1]);
     5c4:	f8c42503          	lw	a0,-116(s0)
     5c8:	64a000ef          	jal	c12 <close>
      close(bb[1]);
     5cc:	f9442503          	lw	a0,-108(s0)
     5d0:	642000ef          	jal	c12 <close>
      char buf[4] = { 0, 0, 0, 0 };
     5d4:	f8042023          	sw	zero,-128(s0)
      read(bb[0], buf+0, 1);
     5d8:	4605                	li	a2,1
     5da:	f8040593          	add	a1,s0,-128
     5de:	f9042503          	lw	a0,-112(s0)
     5e2:	620000ef          	jal	c02 <read>
      read(bb[0], buf+1, 1);
     5e6:	4605                	li	a2,1
     5e8:	f8140593          	add	a1,s0,-127
     5ec:	f9042503          	lw	a0,-112(s0)
     5f0:	612000ef          	jal	c02 <read>
      read(bb[0], buf+2, 1);
     5f4:	4605                	li	a2,1
     5f6:	f8240593          	add	a1,s0,-126
     5fa:	f9042503          	lw	a0,-112(s0)
     5fe:	604000ef          	jal	c02 <read>
      close(bb[0]);
     602:	f9042503          	lw	a0,-112(s0)
     606:	60c000ef          	jal	c12 <close>
      int st1, st2;
      wait(&st1);
     60a:	f8440513          	add	a0,s0,-124
     60e:	5e4000ef          	jal	bf2 <wait>
      wait(&st2);
     612:	f9840513          	add	a0,s0,-104
     616:	5dc000ef          	jal	bf2 <wait>
      if(st1 != 0 || st2 != 0 || strcmp(buf, "hi\n") != 0){
     61a:	f8442783          	lw	a5,-124(s0)
     61e:	f9842b83          	lw	s7,-104(s0)
     622:	0177eb33          	or	s6,a5,s7
     626:	180b1963          	bnez	s6,7b8 <go+0x744>
     62a:	00001597          	auipc	a1,0x1
     62e:	e3e58593          	add	a1,a1,-450 # 1468 <malloc+0x398>
     632:	f8040513          	add	a0,s0,-128
     636:	2c8000ef          	jal	8fe <strcmp>
     63a:	ac0503e3          	beqz	a0,100 <go+0x8c>
     63e:	aab5                	j	7ba <go+0x746>
        fprintf(2, "grind: pipe failed\n");
     640:	00001597          	auipc	a1,0x1
     644:	cb058593          	add	a1,a1,-848 # 12f0 <malloc+0x220>
     648:	4509                	li	a0,2
     64a:	1a9000ef          	jal	ff2 <fprintf>
        exit(1);
     64e:	4505                	li	a0,1
     650:	59a000ef          	jal	bea <exit>
        fprintf(2, "grind: pipe failed\n");
     654:	00001597          	auipc	a1,0x1
     658:	c9c58593          	add	a1,a1,-868 # 12f0 <malloc+0x220>
     65c:	4509                	li	a0,2
     65e:	195000ef          	jal	ff2 <fprintf>
        exit(1);
     662:	4505                	li	a0,1
     664:	586000ef          	jal	bea <exit>
        close(bb[0]);
     668:	f9042503          	lw	a0,-112(s0)
     66c:	5a6000ef          	jal	c12 <close>
        close(bb[1]);
     670:	f9442503          	lw	a0,-108(s0)
     674:	59e000ef          	jal	c12 <close>
        close(aa[0]);
     678:	f8842503          	lw	a0,-120(s0)
     67c:	596000ef          	jal	c12 <close>
        close(1);
     680:	4505                	li	a0,1
     682:	590000ef          	jal	c12 <close>
        if(dup(aa[1]) != 1){
     686:	f8c42503          	lw	a0,-116(s0)
     68a:	5d8000ef          	jal	c62 <dup>
     68e:	4785                	li	a5,1
     690:	00f50c63          	beq	a0,a5,6a8 <go+0x634>
          fprintf(2, "grind: dup failed\n");
     694:	00001597          	auipc	a1,0x1
     698:	d5c58593          	add	a1,a1,-676 # 13f0 <malloc+0x320>
     69c:	4509                	li	a0,2
     69e:	155000ef          	jal	ff2 <fprintf>
          exit(1);
     6a2:	4505                	li	a0,1
     6a4:	546000ef          	jal	bea <exit>
        close(aa[1]);
     6a8:	f8c42503          	lw	a0,-116(s0)
     6ac:	566000ef          	jal	c12 <close>
        char *args[3] = { "echo", "hi", 0 };
     6b0:	00001797          	auipc	a5,0x1
     6b4:	d5878793          	add	a5,a5,-680 # 1408 <malloc+0x338>
     6b8:	f8f43c23          	sd	a5,-104(s0)
     6bc:	00001797          	auipc	a5,0x1
     6c0:	d5478793          	add	a5,a5,-684 # 1410 <malloc+0x340>
     6c4:	faf43023          	sd	a5,-96(s0)
     6c8:	fa043423          	sd	zero,-88(s0)
        exec("grindir/../echo", args);
     6cc:	f9840593          	add	a1,s0,-104
     6d0:	00001517          	auipc	a0,0x1
     6d4:	d4850513          	add	a0,a0,-696 # 1418 <malloc+0x348>
     6d8:	54a000ef          	jal	c22 <exec>
        fprintf(2, "grind: echo: not found\n");
     6dc:	00001597          	auipc	a1,0x1
     6e0:	d4c58593          	add	a1,a1,-692 # 1428 <malloc+0x358>
     6e4:	4509                	li	a0,2
     6e6:	10d000ef          	jal	ff2 <fprintf>
        exit(2);
     6ea:	4509                	li	a0,2
     6ec:	4fe000ef          	jal	bea <exit>
        fprintf(2, "grind: fork failed\n");
     6f0:	00001597          	auipc	a1,0x1
     6f4:	bc058593          	add	a1,a1,-1088 # 12b0 <malloc+0x1e0>
     6f8:	4509                	li	a0,2
     6fa:	0f9000ef          	jal	ff2 <fprintf>
        exit(3);
     6fe:	450d                	li	a0,3
     700:	4ea000ef          	jal	bea <exit>
        close(aa[1]);
     704:	f8c42503          	lw	a0,-116(s0)
     708:	50a000ef          	jal	c12 <close>
        close(bb[0]);
     70c:	f9042503          	lw	a0,-112(s0)
     710:	502000ef          	jal	c12 <close>
        close(0);
     714:	4501                	li	a0,0
     716:	4fc000ef          	jal	c12 <close>
        if(dup(aa[0]) != 0){
     71a:	f8842503          	lw	a0,-120(s0)
     71e:	544000ef          	jal	c62 <dup>
     722:	c919                	beqz	a0,738 <go+0x6c4>
          fprintf(2, "grind: dup failed\n");
     724:	00001597          	auipc	a1,0x1
     728:	ccc58593          	add	a1,a1,-820 # 13f0 <malloc+0x320>
     72c:	4509                	li	a0,2
     72e:	0c5000ef          	jal	ff2 <fprintf>
          exit(4);
     732:	4511                	li	a0,4
     734:	4b6000ef          	jal	bea <exit>
        close(aa[0]);
     738:	f8842503          	lw	a0,-120(s0)
     73c:	4d6000ef          	jal	c12 <close>
        close(1);
     740:	4505                	li	a0,1
     742:	4d0000ef          	jal	c12 <close>
        if(dup(bb[1]) != 1){
     746:	f9442503          	lw	a0,-108(s0)
     74a:	518000ef          	jal	c62 <dup>
     74e:	4785                	li	a5,1
     750:	00f50c63          	beq	a0,a5,768 <go+0x6f4>
          fprintf(2, "grind: dup failed\n");
     754:	00001597          	auipc	a1,0x1
     758:	c9c58593          	add	a1,a1,-868 # 13f0 <malloc+0x320>
     75c:	4509                	li	a0,2
     75e:	095000ef          	jal	ff2 <fprintf>
          exit(5);
     762:	4515                	li	a0,5
     764:	486000ef          	jal	bea <exit>
        close(bb[1]);
     768:	f9442503          	lw	a0,-108(s0)
     76c:	4a6000ef          	jal	c12 <close>
        char *args[2] = { "cat", 0 };
     770:	00001797          	auipc	a5,0x1
     774:	cd078793          	add	a5,a5,-816 # 1440 <malloc+0x370>
     778:	f8f43c23          	sd	a5,-104(s0)
     77c:	fa043023          	sd	zero,-96(s0)
        exec("/cat", args);
     780:	f9840593          	add	a1,s0,-104
     784:	00001517          	auipc	a0,0x1
     788:	cc450513          	add	a0,a0,-828 # 1448 <malloc+0x378>
     78c:	496000ef          	jal	c22 <exec>
        fprintf(2, "grind: cat: not found\n");
     790:	00001597          	auipc	a1,0x1
     794:	cc058593          	add	a1,a1,-832 # 1450 <malloc+0x380>
     798:	4509                	li	a0,2
     79a:	059000ef          	jal	ff2 <fprintf>
        exit(6);
     79e:	4519                	li	a0,6
     7a0:	44a000ef          	jal	bea <exit>
        fprintf(2, "grind: fork failed\n");
     7a4:	00001597          	auipc	a1,0x1
     7a8:	b0c58593          	add	a1,a1,-1268 # 12b0 <malloc+0x1e0>
     7ac:	4509                	li	a0,2
     7ae:	045000ef          	jal	ff2 <fprintf>
        exit(7);
     7b2:	451d                	li	a0,7
     7b4:	436000ef          	jal	bea <exit>
      if(st1 != 0 || st2 != 0 || strcmp(buf, "hi\n") != 0){
     7b8:	8b3e                	mv	s6,a5
        printf("grind: exec pipeline failed %d %d \"%s\"\n", st1, st2, buf);
     7ba:	f8040693          	add	a3,s0,-128
     7be:	865e                	mv	a2,s7
     7c0:	85da                	mv	a1,s6
     7c2:	00001517          	auipc	a0,0x1
     7c6:	cae50513          	add	a0,a0,-850 # 1470 <malloc+0x3a0>
     7ca:	053000ef          	jal	101c <printf>
        exit(1);
     7ce:	4505                	li	a0,1
     7d0:	41a000ef          	jal	bea <exit>

00000000000007d4 <iter>:
  }
}

void
iter()
{
     7d4:	7179                	add	sp,sp,-48
     7d6:	f406                	sd	ra,40(sp)
     7d8:	f022                	sd	s0,32(sp)
     7da:	ec26                	sd	s1,24(sp)
     7dc:	e84a                	sd	s2,16(sp)
     7de:	1800                	add	s0,sp,48
  unlink("a");
     7e0:	00001517          	auipc	a0,0x1
     7e4:	ab050513          	add	a0,a0,-1360 # 1290 <malloc+0x1c0>
     7e8:	452000ef          	jal	c3a <unlink>
  unlink("b");
     7ec:	00001517          	auipc	a0,0x1
     7f0:	a5450513          	add	a0,a0,-1452 # 1240 <malloc+0x170>
     7f4:	446000ef          	jal	c3a <unlink>
  
  int pid1 = fork();
     7f8:	3ea000ef          	jal	be2 <fork>
  if(pid1 < 0){
     7fc:	00054f63          	bltz	a0,81a <iter+0x46>
     800:	84aa                	mv	s1,a0
    printf("grind: fork failed\n");
    exit(1);
  }
  if(pid1 == 0){
     802:	e50d                	bnez	a0,82c <iter+0x58>
    rand_next ^= 31;
     804:	00001717          	auipc	a4,0x1
     808:	7fc70713          	add	a4,a4,2044 # 2000 <rand_next>
     80c:	631c                	ld	a5,0(a4)
     80e:	01f7c793          	xor	a5,a5,31
     812:	e31c                	sd	a5,0(a4)
    go(0);
     814:	4501                	li	a0,0
     816:	85fff0ef          	jal	74 <go>
    printf("grind: fork failed\n");
     81a:	00001517          	auipc	a0,0x1
     81e:	a9650513          	add	a0,a0,-1386 # 12b0 <malloc+0x1e0>
     822:	7fa000ef          	jal	101c <printf>
    exit(1);
     826:	4505                	li	a0,1
     828:	3c2000ef          	jal	bea <exit>
    exit(0);
  }

  int pid2 = fork();
     82c:	3b6000ef          	jal	be2 <fork>
     830:	892a                	mv	s2,a0
  if(pid2 < 0){
     832:	02054063          	bltz	a0,852 <iter+0x7e>
    printf("grind: fork failed\n");
    exit(1);
  }
  if(pid2 == 0){
     836:	e51d                	bnez	a0,864 <iter+0x90>
    rand_next ^= 7177;
     838:	00001697          	auipc	a3,0x1
     83c:	7c868693          	add	a3,a3,1992 # 2000 <rand_next>
     840:	629c                	ld	a5,0(a3)
     842:	6709                	lui	a4,0x2
     844:	c0970713          	add	a4,a4,-1015 # 1c09 <digits+0x709>
     848:	8fb9                	xor	a5,a5,a4
     84a:	e29c                	sd	a5,0(a3)
    go(1);
     84c:	4505                	li	a0,1
     84e:	827ff0ef          	jal	74 <go>
    printf("grind: fork failed\n");
     852:	00001517          	auipc	a0,0x1
     856:	a5e50513          	add	a0,a0,-1442 # 12b0 <malloc+0x1e0>
     85a:	7c2000ef          	jal	101c <printf>
    exit(1);
     85e:	4505                	li	a0,1
     860:	38a000ef          	jal	bea <exit>
    exit(0);
  }

  int st1 = -1;
     864:	57fd                	li	a5,-1
     866:	fcf42e23          	sw	a5,-36(s0)
  wait(&st1);
     86a:	fdc40513          	add	a0,s0,-36
     86e:	384000ef          	jal	bf2 <wait>
  if(st1 != 0){
     872:	fdc42783          	lw	a5,-36(s0)
     876:	eb99                	bnez	a5,88c <iter+0xb8>
    kill(pid1);
    kill(pid2);
  }
  int st2 = -1;
     878:	57fd                	li	a5,-1
     87a:	fcf42c23          	sw	a5,-40(s0)
  wait(&st2);
     87e:	fd840513          	add	a0,s0,-40
     882:	370000ef          	jal	bf2 <wait>

  exit(0);
     886:	4501                	li	a0,0
     888:	362000ef          	jal	bea <exit>
    kill(pid1);
     88c:	8526                	mv	a0,s1
     88e:	38c000ef          	jal	c1a <kill>
    kill(pid2);
     892:	854a                	mv	a0,s2
     894:	386000ef          	jal	c1a <kill>
     898:	b7c5                	j	878 <iter+0xa4>

000000000000089a <main>:
}

int
main()
{
     89a:	1101                	add	sp,sp,-32
     89c:	ec06                	sd	ra,24(sp)
     89e:	e822                	sd	s0,16(sp)
     8a0:	e426                	sd	s1,8(sp)
     8a2:	1000                	add	s0,sp,32
    }
    if(pid > 0){
      wait(0);
    }
    sleep(20);
    rand_next += 1;
     8a4:	00001497          	auipc	s1,0x1
     8a8:	75c48493          	add	s1,s1,1884 # 2000 <rand_next>
     8ac:	a809                	j	8be <main+0x24>
      iter();
     8ae:	f27ff0ef          	jal	7d4 <iter>
    sleep(20);
     8b2:	4551                	li	a0,20
     8b4:	3c6000ef          	jal	c7a <sleep>
    rand_next += 1;
     8b8:	609c                	ld	a5,0(s1)
     8ba:	0785                	add	a5,a5,1
     8bc:	e09c                	sd	a5,0(s1)
    int pid = fork();
     8be:	324000ef          	jal	be2 <fork>
    if(pid == 0){
     8c2:	d575                	beqz	a0,8ae <main+0x14>
    if(pid > 0){
     8c4:	fea057e3          	blez	a0,8b2 <main+0x18>
      wait(0);
     8c8:	4501                	li	a0,0
     8ca:	328000ef          	jal	bf2 <wait>
     8ce:	b7d5                	j	8b2 <main+0x18>

00000000000008d0 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start()
{
     8d0:	1141                	add	sp,sp,-16
     8d2:	e406                	sd	ra,8(sp)
     8d4:	e022                	sd	s0,0(sp)
     8d6:	0800                	add	s0,sp,16
  extern int main();
  main();
     8d8:	fc3ff0ef          	jal	89a <main>
  exit(0);
     8dc:	4501                	li	a0,0
     8de:	30c000ef          	jal	bea <exit>

00000000000008e2 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
     8e2:	1141                	add	sp,sp,-16
     8e4:	e422                	sd	s0,8(sp)
     8e6:	0800                	add	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
     8e8:	87aa                	mv	a5,a0
     8ea:	0585                	add	a1,a1,1
     8ec:	0785                	add	a5,a5,1
     8ee:	fff5c703          	lbu	a4,-1(a1)
     8f2:	fee78fa3          	sb	a4,-1(a5)
     8f6:	fb75                	bnez	a4,8ea <strcpy+0x8>
    ;
  return os;
}
     8f8:	6422                	ld	s0,8(sp)
     8fa:	0141                	add	sp,sp,16
     8fc:	8082                	ret

00000000000008fe <strcmp>:

int
strcmp(const char *p, const char *q)
{
     8fe:	1141                	add	sp,sp,-16
     900:	e422                	sd	s0,8(sp)
     902:	0800                	add	s0,sp,16
  while(*p && *p == *q)
     904:	00054783          	lbu	a5,0(a0)
     908:	cb91                	beqz	a5,91c <strcmp+0x1e>
     90a:	0005c703          	lbu	a4,0(a1)
     90e:	00f71763          	bne	a4,a5,91c <strcmp+0x1e>
    p++, q++;
     912:	0505                	add	a0,a0,1
     914:	0585                	add	a1,a1,1
  while(*p && *p == *q)
     916:	00054783          	lbu	a5,0(a0)
     91a:	fbe5                	bnez	a5,90a <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
     91c:	0005c503          	lbu	a0,0(a1)
}
     920:	40a7853b          	subw	a0,a5,a0
     924:	6422                	ld	s0,8(sp)
     926:	0141                	add	sp,sp,16
     928:	8082                	ret

000000000000092a <strlen>:

uint
strlen(const char *s)
{
     92a:	1141                	add	sp,sp,-16
     92c:	e422                	sd	s0,8(sp)
     92e:	0800                	add	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
     930:	00054783          	lbu	a5,0(a0)
     934:	cf91                	beqz	a5,950 <strlen+0x26>
     936:	0505                	add	a0,a0,1
     938:	87aa                	mv	a5,a0
     93a:	86be                	mv	a3,a5
     93c:	0785                	add	a5,a5,1
     93e:	fff7c703          	lbu	a4,-1(a5)
     942:	ff65                	bnez	a4,93a <strlen+0x10>
     944:	40a6853b          	subw	a0,a3,a0
     948:	2505                	addw	a0,a0,1
    ;
  return n;
}
     94a:	6422                	ld	s0,8(sp)
     94c:	0141                	add	sp,sp,16
     94e:	8082                	ret
  for(n = 0; s[n]; n++)
     950:	4501                	li	a0,0
     952:	bfe5                	j	94a <strlen+0x20>

0000000000000954 <memset>:

void*
memset(void *dst, int c, uint n)
{
     954:	1141                	add	sp,sp,-16
     956:	e422                	sd	s0,8(sp)
     958:	0800                	add	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
     95a:	ca19                	beqz	a2,970 <memset+0x1c>
     95c:	87aa                	mv	a5,a0
     95e:	1602                	sll	a2,a2,0x20
     960:	9201                	srl	a2,a2,0x20
     962:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     966:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
     96a:	0785                	add	a5,a5,1
     96c:	fee79de3          	bne	a5,a4,966 <memset+0x12>
  }
  return dst;
}
     970:	6422                	ld	s0,8(sp)
     972:	0141                	add	sp,sp,16
     974:	8082                	ret

0000000000000976 <strchr>:

char*
strchr(const char *s, char c)
{
     976:	1141                	add	sp,sp,-16
     978:	e422                	sd	s0,8(sp)
     97a:	0800                	add	s0,sp,16
  for(; *s; s++)
     97c:	00054783          	lbu	a5,0(a0)
     980:	cb99                	beqz	a5,996 <strchr+0x20>
    if(*s == c)
     982:	00f58763          	beq	a1,a5,990 <strchr+0x1a>
  for(; *s; s++)
     986:	0505                	add	a0,a0,1
     988:	00054783          	lbu	a5,0(a0)
     98c:	fbfd                	bnez	a5,982 <strchr+0xc>
      return (char*)s;
  return 0;
     98e:	4501                	li	a0,0
}
     990:	6422                	ld	s0,8(sp)
     992:	0141                	add	sp,sp,16
     994:	8082                	ret
  return 0;
     996:	4501                	li	a0,0
     998:	bfe5                	j	990 <strchr+0x1a>

000000000000099a <gets>:

char*
gets(char *buf, int max)
{
     99a:	711d                	add	sp,sp,-96
     99c:	ec86                	sd	ra,88(sp)
     99e:	e8a2                	sd	s0,80(sp)
     9a0:	e4a6                	sd	s1,72(sp)
     9a2:	e0ca                	sd	s2,64(sp)
     9a4:	fc4e                	sd	s3,56(sp)
     9a6:	f852                	sd	s4,48(sp)
     9a8:	f456                	sd	s5,40(sp)
     9aa:	f05a                	sd	s6,32(sp)
     9ac:	ec5e                	sd	s7,24(sp)
     9ae:	1080                	add	s0,sp,96
     9b0:	8baa                	mv	s7,a0
     9b2:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
     9b4:	892a                	mv	s2,a0
     9b6:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
     9b8:	4aa9                	li	s5,10
     9ba:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
     9bc:	89a6                	mv	s3,s1
     9be:	2485                	addw	s1,s1,1
     9c0:	0344d663          	bge	s1,s4,9ec <gets+0x52>
    cc = read(0, &c, 1);
     9c4:	4605                	li	a2,1
     9c6:	faf40593          	add	a1,s0,-81
     9ca:	4501                	li	a0,0
     9cc:	236000ef          	jal	c02 <read>
    if(cc < 1)
     9d0:	00a05e63          	blez	a0,9ec <gets+0x52>
    buf[i++] = c;
     9d4:	faf44783          	lbu	a5,-81(s0)
     9d8:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
     9dc:	01578763          	beq	a5,s5,9ea <gets+0x50>
     9e0:	0905                	add	s2,s2,1
     9e2:	fd679de3          	bne	a5,s6,9bc <gets+0x22>
  for(i=0; i+1 < max; ){
     9e6:	89a6                	mv	s3,s1
     9e8:	a011                	j	9ec <gets+0x52>
     9ea:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
     9ec:	99de                	add	s3,s3,s7
     9ee:	00098023          	sb	zero,0(s3)
  return buf;
}
     9f2:	855e                	mv	a0,s7
     9f4:	60e6                	ld	ra,88(sp)
     9f6:	6446                	ld	s0,80(sp)
     9f8:	64a6                	ld	s1,72(sp)
     9fa:	6906                	ld	s2,64(sp)
     9fc:	79e2                	ld	s3,56(sp)
     9fe:	7a42                	ld	s4,48(sp)
     a00:	7aa2                	ld	s5,40(sp)
     a02:	7b02                	ld	s6,32(sp)
     a04:	6be2                	ld	s7,24(sp)
     a06:	6125                	add	sp,sp,96
     a08:	8082                	ret

0000000000000a0a <stat>:

int
stat(const char *n, struct stat *st)
{
     a0a:	1101                	add	sp,sp,-32
     a0c:	ec06                	sd	ra,24(sp)
     a0e:	e822                	sd	s0,16(sp)
     a10:	e426                	sd	s1,8(sp)
     a12:	e04a                	sd	s2,0(sp)
     a14:	1000                	add	s0,sp,32
     a16:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     a18:	4581                	li	a1,0
     a1a:	210000ef          	jal	c2a <open>
  if(fd < 0)
     a1e:	02054163          	bltz	a0,a40 <stat+0x36>
     a22:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     a24:	85ca                	mv	a1,s2
     a26:	21c000ef          	jal	c42 <fstat>
     a2a:	892a                	mv	s2,a0
  close(fd);
     a2c:	8526                	mv	a0,s1
     a2e:	1e4000ef          	jal	c12 <close>
  return r;
}
     a32:	854a                	mv	a0,s2
     a34:	60e2                	ld	ra,24(sp)
     a36:	6442                	ld	s0,16(sp)
     a38:	64a2                	ld	s1,8(sp)
     a3a:	6902                	ld	s2,0(sp)
     a3c:	6105                	add	sp,sp,32
     a3e:	8082                	ret
    return -1;
     a40:	597d                	li	s2,-1
     a42:	bfc5                	j	a32 <stat+0x28>

0000000000000a44 <atoi>:

int
atoi(const char *s)
{
     a44:	1141                	add	sp,sp,-16
     a46:	e422                	sd	s0,8(sp)
     a48:	0800                	add	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
     a4a:	00054683          	lbu	a3,0(a0)
     a4e:	fd06879b          	addw	a5,a3,-48
     a52:	0ff7f793          	zext.b	a5,a5
     a56:	4625                	li	a2,9
     a58:	02f66863          	bltu	a2,a5,a88 <atoi+0x44>
     a5c:	872a                	mv	a4,a0
  n = 0;
     a5e:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
     a60:	0705                	add	a4,a4,1
     a62:	0025179b          	sllw	a5,a0,0x2
     a66:	9fa9                	addw	a5,a5,a0
     a68:	0017979b          	sllw	a5,a5,0x1
     a6c:	9fb5                	addw	a5,a5,a3
     a6e:	fd07851b          	addw	a0,a5,-48
  while('0' <= *s && *s <= '9')
     a72:	00074683          	lbu	a3,0(a4)
     a76:	fd06879b          	addw	a5,a3,-48
     a7a:	0ff7f793          	zext.b	a5,a5
     a7e:	fef671e3          	bgeu	a2,a5,a60 <atoi+0x1c>
  return n;
}
     a82:	6422                	ld	s0,8(sp)
     a84:	0141                	add	sp,sp,16
     a86:	8082                	ret
  n = 0;
     a88:	4501                	li	a0,0
     a8a:	bfe5                	j	a82 <atoi+0x3e>

0000000000000a8c <itoa>:

char * itoa(int num) {
     a8c:	1141                	add	sp,sp,-16
     a8e:	e422                	sd	s0,8(sp)
     a90:	0800                	add	s0,sp,16
	int i = 0;           // index for string when adding digits
	int start, end;      // used to reverse the digits;
	int isneg = (num < 0); // integer (boolean) indicating num is negative
	char tmpchar;        // temp variable used to swap characters

	if (num == 0) { // zero is a special case
     a92:	cd35                	beqz	a0,b0e <itoa+0x82>
     a94:	00002617          	auipc	a2,0x2
     a98:	97460613          	add	a2,a2,-1676 # 2408 <str.0>
     a9c:	85b2                	mv	a1,a2
     a9e:	872a                	mv	a4,a0
	int i = 0;           // index for string when adding digits
     aa0:	4781                	li	a5,0
		str[i] = '\0'; // NULL terminate string
		return str; // return with the string, "0"
	}     // None of the rest executes for zero

	while (num != 0) { // not zero, convert each digit
		str[i++] = (num % 10) + '0'; // add ASCII char in reverse order
     aa2:	4829                	li	a6,10
     aa4:	88be                	mv	a7,a5
     aa6:	2785                	addw	a5,a5,1
     aa8:	030766bb          	remw	a3,a4,a6
     aac:	0306869b          	addw	a3,a3,48
     ab0:	00d58023          	sb	a3,0(a1)
		num = num / 10; // go to next digit
     ab4:	0307473b          	divw	a4,a4,a6
	while (num != 0) { // not zero, convert each digit
     ab8:	0585                	add	a1,a1,1
     aba:	f76d                	bnez	a4,aa4 <itoa+0x18>
	}

	if (isneg) str[i++] = '-'; // if negative add the minus sign
     abc:	06054463          	bltz	a0,b24 <itoa+0x98>
	str[i] = '\0'; // NULL terminate the string
     ac0:	00002717          	auipc	a4,0x2
     ac4:	94870713          	add	a4,a4,-1720 # 2408 <str.0>
     ac8:	973e                	add	a4,a4,a5
     aca:	00070023          	sb	zero,0(a4)

	// now reverse the string
	start = 0; // initialize start and end to the first and last ASCII
	end = i - 1; // character positions (not the NULL)
     ace:	fff7859b          	addw	a1,a5,-1
	while (start < end) { // swap the char at end with the one at start
     ad2:	02b05763          	blez	a1,b00 <itoa+0x74>
     ad6:	86ba                	mv	a3,a4
     ad8:	fff7871b          	addw	a4,a5,-1
		tmpchar = str[start];
     adc:	00064783          	lbu	a5,0(a2)
		str[start] = str[end];
     ae0:	fff6c503          	lbu	a0,-1(a3)
     ae4:	00a60023          	sb	a0,0(a2)
		str[end] = tmpchar;
     ae8:	fef68fa3          	sb	a5,-1(a3)
		start++;
		end--;
     aec:	fff5879b          	addw	a5,a1,-1
     af0:	0007859b          	sext.w	a1,a5
	while (start < end) { // swap the char at end with the one at start
     af4:	0605                	add	a2,a2,1
     af6:	16fd                	add	a3,a3,-1
     af8:	40f707bb          	subw	a5,a4,a5
     afc:	feb7c0e3          	blt	a5,a1,adc <itoa+0x50>
	}
	return str;
}
     b00:	00002517          	auipc	a0,0x2
     b04:	90850513          	add	a0,a0,-1784 # 2408 <str.0>
     b08:	6422                	ld	s0,8(sp)
     b0a:	0141                	add	sp,sp,16
     b0c:	8082                	ret
		str[i++] = '0'; // set string to "0"
     b0e:	00002797          	auipc	a5,0x2
     b12:	8fa78793          	add	a5,a5,-1798 # 2408 <str.0>
     b16:	03000713          	li	a4,48
     b1a:	00e78023          	sb	a4,0(a5)
		str[i] = '\0'; // NULL terminate string
     b1e:	000780a3          	sb	zero,1(a5)
		return str; // return with the string, "0"
     b22:	bff9                	j	b00 <itoa+0x74>
	if (isneg) str[i++] = '-'; // if negative add the minus sign
     b24:	00002717          	auipc	a4,0x2
     b28:	8e470713          	add	a4,a4,-1820 # 2408 <str.0>
     b2c:	97ba                	add	a5,a5,a4
     b2e:	02d00713          	li	a4,45
     b32:	00e78023          	sb	a4,0(a5)
     b36:	0028879b          	addw	a5,a7,2
     b3a:	b759                	j	ac0 <itoa+0x34>

0000000000000b3c <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
     b3c:	1141                	add	sp,sp,-16
     b3e:	e422                	sd	s0,8(sp)
     b40:	0800                	add	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     b42:	02b57463          	bgeu	a0,a1,b6a <memmove+0x2e>
    while(n-- > 0)
     b46:	00c05f63          	blez	a2,b64 <memmove+0x28>
     b4a:	1602                	sll	a2,a2,0x20
     b4c:	9201                	srl	a2,a2,0x20
     b4e:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     b52:	872a                	mv	a4,a0
      *dst++ = *src++;
     b54:	0585                	add	a1,a1,1
     b56:	0705                	add	a4,a4,1
     b58:	fff5c683          	lbu	a3,-1(a1)
     b5c:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
     b60:	fee79ae3          	bne	a5,a4,b54 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     b64:	6422                	ld	s0,8(sp)
     b66:	0141                	add	sp,sp,16
     b68:	8082                	ret
    dst += n;
     b6a:	00c50733          	add	a4,a0,a2
    src += n;
     b6e:	95b2                	add	a1,a1,a2
    while(n-- > 0)
     b70:	fec05ae3          	blez	a2,b64 <memmove+0x28>
     b74:	fff6079b          	addw	a5,a2,-1
     b78:	1782                	sll	a5,a5,0x20
     b7a:	9381                	srl	a5,a5,0x20
     b7c:	fff7c793          	not	a5,a5
     b80:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     b82:	15fd                	add	a1,a1,-1
     b84:	177d                	add	a4,a4,-1
     b86:	0005c683          	lbu	a3,0(a1)
     b8a:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
     b8e:	fee79ae3          	bne	a5,a4,b82 <memmove+0x46>
     b92:	bfc9                	j	b64 <memmove+0x28>

0000000000000b94 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     b94:	1141                	add	sp,sp,-16
     b96:	e422                	sd	s0,8(sp)
     b98:	0800                	add	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     b9a:	ca05                	beqz	a2,bca <memcmp+0x36>
     b9c:	fff6069b          	addw	a3,a2,-1
     ba0:	1682                	sll	a3,a3,0x20
     ba2:	9281                	srl	a3,a3,0x20
     ba4:	0685                	add	a3,a3,1
     ba6:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
     ba8:	00054783          	lbu	a5,0(a0)
     bac:	0005c703          	lbu	a4,0(a1)
     bb0:	00e79863          	bne	a5,a4,bc0 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
     bb4:	0505                	add	a0,a0,1
    p2++;
     bb6:	0585                	add	a1,a1,1
  while (n-- > 0) {
     bb8:	fed518e3          	bne	a0,a3,ba8 <memcmp+0x14>
  }
  return 0;
     bbc:	4501                	li	a0,0
     bbe:	a019                	j	bc4 <memcmp+0x30>
      return *p1 - *p2;
     bc0:	40e7853b          	subw	a0,a5,a4
}
     bc4:	6422                	ld	s0,8(sp)
     bc6:	0141                	add	sp,sp,16
     bc8:	8082                	ret
  return 0;
     bca:	4501                	li	a0,0
     bcc:	bfe5                	j	bc4 <memcmp+0x30>

0000000000000bce <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     bce:	1141                	add	sp,sp,-16
     bd0:	e406                	sd	ra,8(sp)
     bd2:	e022                	sd	s0,0(sp)
     bd4:	0800                	add	s0,sp,16
  return memmove(dst, src, n);
     bd6:	f67ff0ef          	jal	b3c <memmove>
}
     bda:	60a2                	ld	ra,8(sp)
     bdc:	6402                	ld	s0,0(sp)
     bde:	0141                	add	sp,sp,16
     be0:	8082                	ret

0000000000000be2 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     be2:	4885                	li	a7,1
 ecall
     be4:	00000073          	ecall
 ret
     be8:	8082                	ret

0000000000000bea <exit>:
.global exit
exit:
 li a7, SYS_exit
     bea:	4889                	li	a7,2
 ecall
     bec:	00000073          	ecall
 ret
     bf0:	8082                	ret

0000000000000bf2 <wait>:
.global wait
wait:
 li a7, SYS_wait
     bf2:	488d                	li	a7,3
 ecall
     bf4:	00000073          	ecall
 ret
     bf8:	8082                	ret

0000000000000bfa <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     bfa:	4891                	li	a7,4
 ecall
     bfc:	00000073          	ecall
 ret
     c00:	8082                	ret

0000000000000c02 <read>:
.global read
read:
 li a7, SYS_read
     c02:	4895                	li	a7,5
 ecall
     c04:	00000073          	ecall
 ret
     c08:	8082                	ret

0000000000000c0a <write>:
.global write
write:
 li a7, SYS_write
     c0a:	48c1                	li	a7,16
 ecall
     c0c:	00000073          	ecall
 ret
     c10:	8082                	ret

0000000000000c12 <close>:
.global close
close:
 li a7, SYS_close
     c12:	48d5                	li	a7,21
 ecall
     c14:	00000073          	ecall
 ret
     c18:	8082                	ret

0000000000000c1a <kill>:
.global kill
kill:
 li a7, SYS_kill
     c1a:	4899                	li	a7,6
 ecall
     c1c:	00000073          	ecall
 ret
     c20:	8082                	ret

0000000000000c22 <exec>:
.global exec
exec:
 li a7, SYS_exec
     c22:	489d                	li	a7,7
 ecall
     c24:	00000073          	ecall
 ret
     c28:	8082                	ret

0000000000000c2a <open>:
.global open
open:
 li a7, SYS_open
     c2a:	48bd                	li	a7,15
 ecall
     c2c:	00000073          	ecall
 ret
     c30:	8082                	ret

0000000000000c32 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     c32:	48c5                	li	a7,17
 ecall
     c34:	00000073          	ecall
 ret
     c38:	8082                	ret

0000000000000c3a <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     c3a:	48c9                	li	a7,18
 ecall
     c3c:	00000073          	ecall
 ret
     c40:	8082                	ret

0000000000000c42 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     c42:	48a1                	li	a7,8
 ecall
     c44:	00000073          	ecall
 ret
     c48:	8082                	ret

0000000000000c4a <link>:
.global link
link:
 li a7, SYS_link
     c4a:	48cd                	li	a7,19
 ecall
     c4c:	00000073          	ecall
 ret
     c50:	8082                	ret

0000000000000c52 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     c52:	48d1                	li	a7,20
 ecall
     c54:	00000073          	ecall
 ret
     c58:	8082                	ret

0000000000000c5a <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     c5a:	48a5                	li	a7,9
 ecall
     c5c:	00000073          	ecall
 ret
     c60:	8082                	ret

0000000000000c62 <dup>:
.global dup
dup:
 li a7, SYS_dup
     c62:	48a9                	li	a7,10
 ecall
     c64:	00000073          	ecall
 ret
     c68:	8082                	ret

0000000000000c6a <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     c6a:	48ad                	li	a7,11
 ecall
     c6c:	00000073          	ecall
 ret
     c70:	8082                	ret

0000000000000c72 <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
     c72:	48b1                	li	a7,12
 ecall
     c74:	00000073          	ecall
 ret
     c78:	8082                	ret

0000000000000c7a <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
     c7a:	48b5                	li	a7,13
 ecall
     c7c:	00000073          	ecall
 ret
     c80:	8082                	ret

0000000000000c82 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     c82:	48b9                	li	a7,14
 ecall
     c84:	00000073          	ecall
 ret
     c88:	8082                	ret

0000000000000c8a <nice>:
.global nice
nice:
 li a7, SYS_nice
     c8a:	48d9                	li	a7,22
 ecall
     c8c:	00000073          	ecall
 ret
     c90:	8082                	ret

0000000000000c92 <getpri>:
.global getpri
getpri:
 li a7, SYS_getpri
     c92:	48dd                	li	a7,23
 ecall
     c94:	00000073          	ecall
 ret
     c98:	8082                	ret

0000000000000c9a <setpri>:
.global setpri
setpri:
 li a7, SYS_setpri
     c9a:	48e1                	li	a7,24
 ecall
     c9c:	00000073          	ecall
 ret
     ca0:	8082                	ret

0000000000000ca2 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     ca2:	1101                	add	sp,sp,-32
     ca4:	ec06                	sd	ra,24(sp)
     ca6:	e822                	sd	s0,16(sp)
     ca8:	1000                	add	s0,sp,32
     caa:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     cae:	4605                	li	a2,1
     cb0:	fef40593          	add	a1,s0,-17
     cb4:	f57ff0ef          	jal	c0a <write>
}
     cb8:	60e2                	ld	ra,24(sp)
     cba:	6442                	ld	s0,16(sp)
     cbc:	6105                	add	sp,sp,32
     cbe:	8082                	ret

0000000000000cc0 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
     cc0:	7139                	add	sp,sp,-64
     cc2:	fc06                	sd	ra,56(sp)
     cc4:	f822                	sd	s0,48(sp)
     cc6:	f426                	sd	s1,40(sp)
     cc8:	f04a                	sd	s2,32(sp)
     cca:	ec4e                	sd	s3,24(sp)
     ccc:	0080                	add	s0,sp,64
     cce:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
     cd0:	c299                	beqz	a3,cd6 <printint+0x16>
     cd2:	0805c763          	bltz	a1,d60 <printint+0xa0>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
     cd6:	2581                	sext.w	a1,a1
  neg = 0;
     cd8:	4881                	li	a7,0
     cda:	fc040693          	add	a3,s0,-64
  }

  i = 0;
     cde:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
     ce0:	2601                	sext.w	a2,a2
     ce2:	00001517          	auipc	a0,0x1
     ce6:	81e50513          	add	a0,a0,-2018 # 1500 <digits>
     cea:	883a                	mv	a6,a4
     cec:	2705                	addw	a4,a4,1
     cee:	02c5f7bb          	remuw	a5,a1,a2
     cf2:	1782                	sll	a5,a5,0x20
     cf4:	9381                	srl	a5,a5,0x20
     cf6:	97aa                	add	a5,a5,a0
     cf8:	0007c783          	lbu	a5,0(a5)
     cfc:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
     d00:	0005879b          	sext.w	a5,a1
     d04:	02c5d5bb          	divuw	a1,a1,a2
     d08:	0685                	add	a3,a3,1
     d0a:	fec7f0e3          	bgeu	a5,a2,cea <printint+0x2a>
  if(neg)
     d0e:	00088c63          	beqz	a7,d26 <printint+0x66>
    buf[i++] = '-';
     d12:	fd070793          	add	a5,a4,-48
     d16:	00878733          	add	a4,a5,s0
     d1a:	02d00793          	li	a5,45
     d1e:	fef70823          	sb	a5,-16(a4)
     d22:	0028071b          	addw	a4,a6,2

  while(--i >= 0)
     d26:	02e05663          	blez	a4,d52 <printint+0x92>
     d2a:	fc040793          	add	a5,s0,-64
     d2e:	00e78933          	add	s2,a5,a4
     d32:	fff78993          	add	s3,a5,-1
     d36:	99ba                	add	s3,s3,a4
     d38:	377d                	addw	a4,a4,-1
     d3a:	1702                	sll	a4,a4,0x20
     d3c:	9301                	srl	a4,a4,0x20
     d3e:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     d42:	fff94583          	lbu	a1,-1(s2)
     d46:	8526                	mv	a0,s1
     d48:	f5bff0ef          	jal	ca2 <putc>
  while(--i >= 0)
     d4c:	197d                	add	s2,s2,-1
     d4e:	ff391ae3          	bne	s2,s3,d42 <printint+0x82>
}
     d52:	70e2                	ld	ra,56(sp)
     d54:	7442                	ld	s0,48(sp)
     d56:	74a2                	ld	s1,40(sp)
     d58:	7902                	ld	s2,32(sp)
     d5a:	69e2                	ld	s3,24(sp)
     d5c:	6121                	add	sp,sp,64
     d5e:	8082                	ret
    x = -xx;
     d60:	40b005bb          	negw	a1,a1
    neg = 1;
     d64:	4885                	li	a7,1
    x = -xx;
     d66:	bf95                	j	cda <printint+0x1a>

0000000000000d68 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     d68:	711d                	add	sp,sp,-96
     d6a:	ec86                	sd	ra,88(sp)
     d6c:	e8a2                	sd	s0,80(sp)
     d6e:	e4a6                	sd	s1,72(sp)
     d70:	e0ca                	sd	s2,64(sp)
     d72:	fc4e                	sd	s3,56(sp)
     d74:	f852                	sd	s4,48(sp)
     d76:	f456                	sd	s5,40(sp)
     d78:	f05a                	sd	s6,32(sp)
     d7a:	ec5e                	sd	s7,24(sp)
     d7c:	e862                	sd	s8,16(sp)
     d7e:	e466                	sd	s9,8(sp)
     d80:	e06a                	sd	s10,0(sp)
     d82:	1080                	add	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
     d84:	0005c903          	lbu	s2,0(a1)
     d88:	24090763          	beqz	s2,fd6 <vprintf+0x26e>
     d8c:	8b2a                	mv	s6,a0
     d8e:	8a2e                	mv	s4,a1
     d90:	8bb2                	mv	s7,a2
  state = 0;
     d92:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
     d94:	4481                	li	s1,0
     d96:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
     d98:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
     d9c:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
     da0:	06c00c93          	li	s9,108
     da4:	a005                	j	dc4 <vprintf+0x5c>
        putc(fd, c0);
     da6:	85ca                	mv	a1,s2
     da8:	855a                	mv	a0,s6
     daa:	ef9ff0ef          	jal	ca2 <putc>
     dae:	a019                	j	db4 <vprintf+0x4c>
    } else if(state == '%'){
     db0:	03598263          	beq	s3,s5,dd4 <vprintf+0x6c>
  for(i = 0; fmt[i]; i++){
     db4:	2485                	addw	s1,s1,1
     db6:	8726                	mv	a4,s1
     db8:	009a07b3          	add	a5,s4,s1
     dbc:	0007c903          	lbu	s2,0(a5)
     dc0:	20090b63          	beqz	s2,fd6 <vprintf+0x26e>
    c0 = fmt[i] & 0xff;
     dc4:	0009079b          	sext.w	a5,s2
    if(state == 0){
     dc8:	fe0994e3          	bnez	s3,db0 <vprintf+0x48>
      if(c0 == '%'){
     dcc:	fd579de3          	bne	a5,s5,da6 <vprintf+0x3e>
        state = '%';
     dd0:	89be                	mv	s3,a5
     dd2:	b7cd                	j	db4 <vprintf+0x4c>
      if(c0) c1 = fmt[i+1] & 0xff;
     dd4:	c7c9                	beqz	a5,e5e <vprintf+0xf6>
     dd6:	00ea06b3          	add	a3,s4,a4
     dda:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
     dde:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
     de0:	c681                	beqz	a3,de8 <vprintf+0x80>
     de2:	9752                	add	a4,a4,s4
     de4:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
     de8:	03878f63          	beq	a5,s8,e26 <vprintf+0xbe>
      } else if(c0 == 'l' && c1 == 'd'){
     dec:	05978963          	beq	a5,s9,e3e <vprintf+0xd6>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
     df0:	07500713          	li	a4,117
     df4:	0ee78363          	beq	a5,a4,eda <vprintf+0x172>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
     df8:	07800713          	li	a4,120
     dfc:	12e78563          	beq	a5,a4,f26 <vprintf+0x1be>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
     e00:	07000713          	li	a4,112
     e04:	14e78a63          	beq	a5,a4,f58 <vprintf+0x1f0>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 's'){
     e08:	07300713          	li	a4,115
     e0c:	18e78863          	beq	a5,a4,f9c <vprintf+0x234>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
     e10:	02500713          	li	a4,37
     e14:	04e79563          	bne	a5,a4,e5e <vprintf+0xf6>
        putc(fd, '%');
     e18:	02500593          	li	a1,37
     e1c:	855a                	mv	a0,s6
     e1e:	e85ff0ef          	jal	ca2 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c);
      }
#endif
      state = 0;
     e22:	4981                	li	s3,0
     e24:	bf41                	j	db4 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 1);
     e26:	008b8913          	add	s2,s7,8
     e2a:	4685                	li	a3,1
     e2c:	4629                	li	a2,10
     e2e:	000ba583          	lw	a1,0(s7)
     e32:	855a                	mv	a0,s6
     e34:	e8dff0ef          	jal	cc0 <printint>
     e38:	8bca                	mv	s7,s2
      state = 0;
     e3a:	4981                	li	s3,0
     e3c:	bfa5                	j	db4 <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'd'){
     e3e:	06400793          	li	a5,100
     e42:	02f68963          	beq	a3,a5,e74 <vprintf+0x10c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     e46:	06c00793          	li	a5,108
     e4a:	04f68263          	beq	a3,a5,e8e <vprintf+0x126>
      } else if(c0 == 'l' && c1 == 'u'){
     e4e:	07500793          	li	a5,117
     e52:	0af68063          	beq	a3,a5,ef2 <vprintf+0x18a>
      } else if(c0 == 'l' && c1 == 'x'){
     e56:	07800793          	li	a5,120
     e5a:	0ef68263          	beq	a3,a5,f3e <vprintf+0x1d6>
        putc(fd, '%');
     e5e:	02500593          	li	a1,37
     e62:	855a                	mv	a0,s6
     e64:	e3fff0ef          	jal	ca2 <putc>
        putc(fd, c0);
     e68:	85ca                	mv	a1,s2
     e6a:	855a                	mv	a0,s6
     e6c:	e37ff0ef          	jal	ca2 <putc>
      state = 0;
     e70:	4981                	li	s3,0
     e72:	b789                	j	db4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
     e74:	008b8913          	add	s2,s7,8
     e78:	4685                	li	a3,1
     e7a:	4629                	li	a2,10
     e7c:	000ba583          	lw	a1,0(s7)
     e80:	855a                	mv	a0,s6
     e82:	e3fff0ef          	jal	cc0 <printint>
        i += 1;
     e86:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     e88:	8bca                	mv	s7,s2
      state = 0;
     e8a:	4981                	li	s3,0
        i += 1;
     e8c:	b725                	j	db4 <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     e8e:	06400793          	li	a5,100
     e92:	02f60763          	beq	a2,a5,ec0 <vprintf+0x158>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
     e96:	07500793          	li	a5,117
     e9a:	06f60963          	beq	a2,a5,f0c <vprintf+0x1a4>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
     e9e:	07800793          	li	a5,120
     ea2:	faf61ee3          	bne	a2,a5,e5e <vprintf+0xf6>
        printint(fd, va_arg(ap, uint64), 16, 0);
     ea6:	008b8913          	add	s2,s7,8
     eaa:	4681                	li	a3,0
     eac:	4641                	li	a2,16
     eae:	000ba583          	lw	a1,0(s7)
     eb2:	855a                	mv	a0,s6
     eb4:	e0dff0ef          	jal	cc0 <printint>
        i += 2;
     eb8:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     eba:	8bca                	mv	s7,s2
      state = 0;
     ebc:	4981                	li	s3,0
        i += 2;
     ebe:	bddd                	j	db4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
     ec0:	008b8913          	add	s2,s7,8
     ec4:	4685                	li	a3,1
     ec6:	4629                	li	a2,10
     ec8:	000ba583          	lw	a1,0(s7)
     ecc:	855a                	mv	a0,s6
     ece:	df3ff0ef          	jal	cc0 <printint>
        i += 2;
     ed2:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     ed4:	8bca                	mv	s7,s2
      state = 0;
     ed6:	4981                	li	s3,0
        i += 2;
     ed8:	bdf1                	j	db4 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 0);
     eda:	008b8913          	add	s2,s7,8
     ede:	4681                	li	a3,0
     ee0:	4629                	li	a2,10
     ee2:	000ba583          	lw	a1,0(s7)
     ee6:	855a                	mv	a0,s6
     ee8:	dd9ff0ef          	jal	cc0 <printint>
     eec:	8bca                	mv	s7,s2
      state = 0;
     eee:	4981                	li	s3,0
     ef0:	b5d1                	j	db4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
     ef2:	008b8913          	add	s2,s7,8
     ef6:	4681                	li	a3,0
     ef8:	4629                	li	a2,10
     efa:	000ba583          	lw	a1,0(s7)
     efe:	855a                	mv	a0,s6
     f00:	dc1ff0ef          	jal	cc0 <printint>
        i += 1;
     f04:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     f06:	8bca                	mv	s7,s2
      state = 0;
     f08:	4981                	li	s3,0
        i += 1;
     f0a:	b56d                	j	db4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
     f0c:	008b8913          	add	s2,s7,8
     f10:	4681                	li	a3,0
     f12:	4629                	li	a2,10
     f14:	000ba583          	lw	a1,0(s7)
     f18:	855a                	mv	a0,s6
     f1a:	da7ff0ef          	jal	cc0 <printint>
        i += 2;
     f1e:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     f20:	8bca                	mv	s7,s2
      state = 0;
     f22:	4981                	li	s3,0
        i += 2;
     f24:	bd41                	j	db4 <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 16, 0);
     f26:	008b8913          	add	s2,s7,8
     f2a:	4681                	li	a3,0
     f2c:	4641                	li	a2,16
     f2e:	000ba583          	lw	a1,0(s7)
     f32:	855a                	mv	a0,s6
     f34:	d8dff0ef          	jal	cc0 <printint>
     f38:	8bca                	mv	s7,s2
      state = 0;
     f3a:	4981                	li	s3,0
     f3c:	bda5                	j	db4 <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 16, 0);
     f3e:	008b8913          	add	s2,s7,8
     f42:	4681                	li	a3,0
     f44:	4641                	li	a2,16
     f46:	000ba583          	lw	a1,0(s7)
     f4a:	855a                	mv	a0,s6
     f4c:	d75ff0ef          	jal	cc0 <printint>
        i += 1;
     f50:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
     f52:	8bca                	mv	s7,s2
      state = 0;
     f54:	4981                	li	s3,0
        i += 1;
     f56:	bdb9                	j	db4 <vprintf+0x4c>
        printptr(fd, va_arg(ap, uint64));
     f58:	008b8d13          	add	s10,s7,8
     f5c:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
     f60:	03000593          	li	a1,48
     f64:	855a                	mv	a0,s6
     f66:	d3dff0ef          	jal	ca2 <putc>
  putc(fd, 'x');
     f6a:	07800593          	li	a1,120
     f6e:	855a                	mv	a0,s6
     f70:	d33ff0ef          	jal	ca2 <putc>
     f74:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
     f76:	00000b97          	auipc	s7,0x0
     f7a:	58ab8b93          	add	s7,s7,1418 # 1500 <digits>
     f7e:	03c9d793          	srl	a5,s3,0x3c
     f82:	97de                	add	a5,a5,s7
     f84:	0007c583          	lbu	a1,0(a5)
     f88:	855a                	mv	a0,s6
     f8a:	d19ff0ef          	jal	ca2 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
     f8e:	0992                	sll	s3,s3,0x4
     f90:	397d                	addw	s2,s2,-1
     f92:	fe0916e3          	bnez	s2,f7e <vprintf+0x216>
        printptr(fd, va_arg(ap, uint64));
     f96:	8bea                	mv	s7,s10
      state = 0;
     f98:	4981                	li	s3,0
     f9a:	bd29                	j	db4 <vprintf+0x4c>
        if((s = va_arg(ap, char*)) == 0)
     f9c:	008b8993          	add	s3,s7,8
     fa0:	000bb903          	ld	s2,0(s7)
     fa4:	00090f63          	beqz	s2,fc2 <vprintf+0x25a>
        for(; *s; s++)
     fa8:	00094583          	lbu	a1,0(s2)
     fac:	c195                	beqz	a1,fd0 <vprintf+0x268>
          putc(fd, *s);
     fae:	855a                	mv	a0,s6
     fb0:	cf3ff0ef          	jal	ca2 <putc>
        for(; *s; s++)
     fb4:	0905                	add	s2,s2,1
     fb6:	00094583          	lbu	a1,0(s2)
     fba:	f9f5                	bnez	a1,fae <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
     fbc:	8bce                	mv	s7,s3
      state = 0;
     fbe:	4981                	li	s3,0
     fc0:	bbd5                	j	db4 <vprintf+0x4c>
          s = "(null)";
     fc2:	00000917          	auipc	s2,0x0
     fc6:	53690913          	add	s2,s2,1334 # 14f8 <malloc+0x428>
        for(; *s; s++)
     fca:	02800593          	li	a1,40
     fce:	b7c5                	j	fae <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
     fd0:	8bce                	mv	s7,s3
      state = 0;
     fd2:	4981                	li	s3,0
     fd4:	b3c5                	j	db4 <vprintf+0x4c>
    }
  }
}
     fd6:	60e6                	ld	ra,88(sp)
     fd8:	6446                	ld	s0,80(sp)
     fda:	64a6                	ld	s1,72(sp)
     fdc:	6906                	ld	s2,64(sp)
     fde:	79e2                	ld	s3,56(sp)
     fe0:	7a42                	ld	s4,48(sp)
     fe2:	7aa2                	ld	s5,40(sp)
     fe4:	7b02                	ld	s6,32(sp)
     fe6:	6be2                	ld	s7,24(sp)
     fe8:	6c42                	ld	s8,16(sp)
     fea:	6ca2                	ld	s9,8(sp)
     fec:	6d02                	ld	s10,0(sp)
     fee:	6125                	add	sp,sp,96
     ff0:	8082                	ret

0000000000000ff2 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
     ff2:	715d                	add	sp,sp,-80
     ff4:	ec06                	sd	ra,24(sp)
     ff6:	e822                	sd	s0,16(sp)
     ff8:	1000                	add	s0,sp,32
     ffa:	e010                	sd	a2,0(s0)
     ffc:	e414                	sd	a3,8(s0)
     ffe:	e818                	sd	a4,16(s0)
    1000:	ec1c                	sd	a5,24(s0)
    1002:	03043023          	sd	a6,32(s0)
    1006:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    100a:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    100e:	8622                	mv	a2,s0
    1010:	d59ff0ef          	jal	d68 <vprintf>
}
    1014:	60e2                	ld	ra,24(sp)
    1016:	6442                	ld	s0,16(sp)
    1018:	6161                	add	sp,sp,80
    101a:	8082                	ret

000000000000101c <printf>:

void
printf(const char *fmt, ...)
{
    101c:	711d                	add	sp,sp,-96
    101e:	ec06                	sd	ra,24(sp)
    1020:	e822                	sd	s0,16(sp)
    1022:	1000                	add	s0,sp,32
    1024:	e40c                	sd	a1,8(s0)
    1026:	e810                	sd	a2,16(s0)
    1028:	ec14                	sd	a3,24(s0)
    102a:	f018                	sd	a4,32(s0)
    102c:	f41c                	sd	a5,40(s0)
    102e:	03043823          	sd	a6,48(s0)
    1032:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    1036:	00840613          	add	a2,s0,8
    103a:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    103e:	85aa                	mv	a1,a0
    1040:	4505                	li	a0,1
    1042:	d27ff0ef          	jal	d68 <vprintf>
}
    1046:	60e2                	ld	ra,24(sp)
    1048:	6442                	ld	s0,16(sp)
    104a:	6125                	add	sp,sp,96
    104c:	8082                	ret

000000000000104e <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    104e:	1141                	add	sp,sp,-16
    1050:	e422                	sd	s0,8(sp)
    1052:	0800                	add	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
    1054:	ff050693          	add	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1058:	00001797          	auipc	a5,0x1
    105c:	fb87b783          	ld	a5,-72(a5) # 2010 <freep>
    1060:	a02d                	j	108a <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
    1062:	4618                	lw	a4,8(a2)
    1064:	9f2d                	addw	a4,a4,a1
    1066:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    106a:	6398                	ld	a4,0(a5)
    106c:	6310                	ld	a2,0(a4)
    106e:	a83d                	j	10ac <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
    1070:	ff852703          	lw	a4,-8(a0)
    1074:	9f31                	addw	a4,a4,a2
    1076:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1078:	ff053683          	ld	a3,-16(a0)
    107c:	a091                	j	10c0 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    107e:	6398                	ld	a4,0(a5)
    1080:	00e7e463          	bltu	a5,a4,1088 <free+0x3a>
    1084:	00e6ea63          	bltu	a3,a4,1098 <free+0x4a>
{
    1088:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    108a:	fed7fae3          	bgeu	a5,a3,107e <free+0x30>
    108e:	6398                	ld	a4,0(a5)
    1090:	00e6e463          	bltu	a3,a4,1098 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1094:	fee7eae3          	bltu	a5,a4,1088 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
    1098:	ff852583          	lw	a1,-8(a0)
    109c:	6390                	ld	a2,0(a5)
    109e:	02059813          	sll	a6,a1,0x20
    10a2:	01c85713          	srl	a4,a6,0x1c
    10a6:	9736                	add	a4,a4,a3
    10a8:	fae60de3          	beq	a2,a4,1062 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
    10ac:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
    10b0:	4790                	lw	a2,8(a5)
    10b2:	02061593          	sll	a1,a2,0x20
    10b6:	01c5d713          	srl	a4,a1,0x1c
    10ba:	973e                	add	a4,a4,a5
    10bc:	fae68ae3          	beq	a3,a4,1070 <free+0x22>
    p->s.ptr = bp->s.ptr;
    10c0:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    10c2:	00001717          	auipc	a4,0x1
    10c6:	f4f73723          	sd	a5,-178(a4) # 2010 <freep>
}
    10ca:	6422                	ld	s0,8(sp)
    10cc:	0141                	add	sp,sp,16
    10ce:	8082                	ret

00000000000010d0 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
    10d0:	7139                	add	sp,sp,-64
    10d2:	fc06                	sd	ra,56(sp)
    10d4:	f822                	sd	s0,48(sp)
    10d6:	f426                	sd	s1,40(sp)
    10d8:	f04a                	sd	s2,32(sp)
    10da:	ec4e                	sd	s3,24(sp)
    10dc:	e852                	sd	s4,16(sp)
    10de:	e456                	sd	s5,8(sp)
    10e0:	e05a                	sd	s6,0(sp)
    10e2:	0080                	add	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    10e4:	02051493          	sll	s1,a0,0x20
    10e8:	9081                	srl	s1,s1,0x20
    10ea:	04bd                	add	s1,s1,15
    10ec:	8091                	srl	s1,s1,0x4
    10ee:	0014899b          	addw	s3,s1,1
    10f2:	0485                	add	s1,s1,1
  if((prevp = freep) == 0){
    10f4:	00001517          	auipc	a0,0x1
    10f8:	f1c53503          	ld	a0,-228(a0) # 2010 <freep>
    10fc:	c515                	beqz	a0,1128 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    10fe:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1100:	4798                	lw	a4,8(a5)
    1102:	02977f63          	bgeu	a4,s1,1140 <malloc+0x70>
  if(nu < 4096)
    1106:	8a4e                	mv	s4,s3
    1108:	0009871b          	sext.w	a4,s3
    110c:	6685                	lui	a3,0x1
    110e:	00d77363          	bgeu	a4,a3,1114 <malloc+0x44>
    1112:	6a05                	lui	s4,0x1
    1114:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    1118:	004a1a1b          	sllw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    111c:	00001917          	auipc	s2,0x1
    1120:	ef490913          	add	s2,s2,-268 # 2010 <freep>
  if(p == (char*)-1)
    1124:	5afd                	li	s5,-1
    1126:	a885                	j	1196 <malloc+0xc6>
    base.s.ptr = freep = prevp = &base;
    1128:	00001797          	auipc	a5,0x1
    112c:	2f878793          	add	a5,a5,760 # 2420 <base>
    1130:	00001717          	auipc	a4,0x1
    1134:	eef73023          	sd	a5,-288(a4) # 2010 <freep>
    1138:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    113a:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    113e:	b7e1                	j	1106 <malloc+0x36>
      if(p->s.size == nunits)
    1140:	02e48c63          	beq	s1,a4,1178 <malloc+0xa8>
        p->s.size -= nunits;
    1144:	4137073b          	subw	a4,a4,s3
    1148:	c798                	sw	a4,8(a5)
        p += p->s.size;
    114a:	02071693          	sll	a3,a4,0x20
    114e:	01c6d713          	srl	a4,a3,0x1c
    1152:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1154:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1158:	00001717          	auipc	a4,0x1
    115c:	eaa73c23          	sd	a0,-328(a4) # 2010 <freep>
      return (void*)(p + 1);
    1160:	01078513          	add	a0,a5,16
      if((p = morecore(nunits)) == 0)
        return 0;
  }
}
    1164:	70e2                	ld	ra,56(sp)
    1166:	7442                	ld	s0,48(sp)
    1168:	74a2                	ld	s1,40(sp)
    116a:	7902                	ld	s2,32(sp)
    116c:	69e2                	ld	s3,24(sp)
    116e:	6a42                	ld	s4,16(sp)
    1170:	6aa2                	ld	s5,8(sp)
    1172:	6b02                	ld	s6,0(sp)
    1174:	6121                	add	sp,sp,64
    1176:	8082                	ret
        prevp->s.ptr = p->s.ptr;
    1178:	6398                	ld	a4,0(a5)
    117a:	e118                	sd	a4,0(a0)
    117c:	bff1                	j	1158 <malloc+0x88>
  hp->s.size = nu;
    117e:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    1182:	0541                	add	a0,a0,16
    1184:	ecbff0ef          	jal	104e <free>
  return freep;
    1188:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
    118c:	dd61                	beqz	a0,1164 <malloc+0x94>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    118e:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1190:	4798                	lw	a4,8(a5)
    1192:	fa9777e3          	bgeu	a4,s1,1140 <malloc+0x70>
    if(p == freep)
    1196:	00093703          	ld	a4,0(s2)
    119a:	853e                	mv	a0,a5
    119c:	fef719e3          	bne	a4,a5,118e <malloc+0xbe>
  p = sbrk(nu * sizeof(Header));
    11a0:	8552                	mv	a0,s4
    11a2:	ad1ff0ef          	jal	c72 <sbrk>
  if(p == (char*)-1)
    11a6:	fd551ce3          	bne	a0,s5,117e <malloc+0xae>
        return 0;
    11aa:	4501                	li	a0,0
    11ac:	bf65                	j	1164 <malloc+0x94>
