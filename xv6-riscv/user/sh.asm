
user/_sh:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <getcmd>:
  exit(0);
}

int
getcmd(char *buf, int nbuf)
{
       0:	1101                	add	sp,sp,-32
       2:	ec06                	sd	ra,24(sp)
       4:	e822                	sd	s0,16(sp)
       6:	e426                	sd	s1,8(sp)
       8:	e04a                	sd	s2,0(sp)
       a:	1000                	add	s0,sp,32
       c:	84aa                	mv	s1,a0
       e:	892e                	mv	s2,a1
  write(2, "$ ", 2);
      10:	4609                	li	a2,2
      12:	00001597          	auipc	a1,0x1
      16:	26e58593          	add	a1,a1,622 # 1280 <malloc+0xe8>
      1a:	4509                	li	a0,2
      1c:	4b7000ef          	jal	cd2 <write>
  memset(buf, 0, nbuf);
      20:	864a                	mv	a2,s2
      22:	4581                	li	a1,0
      24:	8526                	mv	a0,s1
      26:	1f7000ef          	jal	a1c <memset>
  gets(buf, nbuf);
      2a:	85ca                	mv	a1,s2
      2c:	8526                	mv	a0,s1
      2e:	235000ef          	jal	a62 <gets>
  if(buf[0] == 0) // EOF
      32:	0004c503          	lbu	a0,0(s1)
      36:	00153513          	seqz	a0,a0
    return -1;
  return 0;
}
      3a:	40a00533          	neg	a0,a0
      3e:	60e2                	ld	ra,24(sp)
      40:	6442                	ld	s0,16(sp)
      42:	64a2                	ld	s1,8(sp)
      44:	6902                	ld	s2,0(sp)
      46:	6105                	add	sp,sp,32
      48:	8082                	ret

000000000000004a <panic>:
  exit(0);
}

void
panic(char *s)
{
      4a:	1141                	add	sp,sp,-16
      4c:	e406                	sd	ra,8(sp)
      4e:	e022                	sd	s0,0(sp)
      50:	0800                	add	s0,sp,16
      52:	862a                	mv	a2,a0
  fprintf(2, "%s\n", s);
      54:	00001597          	auipc	a1,0x1
      58:	23458593          	add	a1,a1,564 # 1288 <malloc+0xf0>
      5c:	4509                	li	a0,2
      5e:	05c010ef          	jal	10ba <fprintf>
  exit(1);
      62:	4505                	li	a0,1
      64:	44f000ef          	jal	cb2 <exit>

0000000000000068 <fork1>:
}

int
fork1(void)
{
      68:	1141                	add	sp,sp,-16
      6a:	e406                	sd	ra,8(sp)
      6c:	e022                	sd	s0,0(sp)
      6e:	0800                	add	s0,sp,16
  int pid;

  pid = fork();
      70:	43b000ef          	jal	caa <fork>
  if(pid == -1)
      74:	57fd                	li	a5,-1
      76:	00f50663          	beq	a0,a5,82 <fork1+0x1a>
    panic("fork");
  return pid;
}
      7a:	60a2                	ld	ra,8(sp)
      7c:	6402                	ld	s0,0(sp)
      7e:	0141                	add	sp,sp,16
      80:	8082                	ret
    panic("fork");
      82:	00001517          	auipc	a0,0x1
      86:	20e50513          	add	a0,a0,526 # 1290 <malloc+0xf8>
      8a:	fc1ff0ef          	jal	4a <panic>

000000000000008e <runcmd>:
{
      8e:	7179                	add	sp,sp,-48
      90:	f406                	sd	ra,40(sp)
      92:	f022                	sd	s0,32(sp)
      94:	ec26                	sd	s1,24(sp)
      96:	1800                	add	s0,sp,48
  if(cmd == 0)
      98:	c10d                	beqz	a0,ba <runcmd+0x2c>
      9a:	84aa                	mv	s1,a0
  switch(cmd->type){
      9c:	4118                	lw	a4,0(a0)
      9e:	4795                	li	a5,5
      a0:	02e7e063          	bltu	a5,a4,c0 <runcmd+0x32>
      a4:	00056783          	lwu	a5,0(a0)
      a8:	078a                	sll	a5,a5,0x2
      aa:	00001717          	auipc	a4,0x1
      ae:	2e670713          	add	a4,a4,742 # 1390 <malloc+0x1f8>
      b2:	97ba                	add	a5,a5,a4
      b4:	439c                	lw	a5,0(a5)
      b6:	97ba                	add	a5,a5,a4
      b8:	8782                	jr	a5
    exit(1);
      ba:	4505                	li	a0,1
      bc:	3f7000ef          	jal	cb2 <exit>
    panic("runcmd");
      c0:	00001517          	auipc	a0,0x1
      c4:	1d850513          	add	a0,a0,472 # 1298 <malloc+0x100>
      c8:	f83ff0ef          	jal	4a <panic>
    if(ecmd->argv[0] == 0)
      cc:	6508                	ld	a0,8(a0)
      ce:	c105                	beqz	a0,ee <runcmd+0x60>
    exec(ecmd->argv[0], ecmd->argv);
      d0:	00848593          	add	a1,s1,8
      d4:	417000ef          	jal	cea <exec>
    fprintf(2, "exec %s failed\n", ecmd->argv[0]);
      d8:	6490                	ld	a2,8(s1)
      da:	00001597          	auipc	a1,0x1
      de:	1c658593          	add	a1,a1,454 # 12a0 <malloc+0x108>
      e2:	4509                	li	a0,2
      e4:	7d7000ef          	jal	10ba <fprintf>
  exit(0);
      e8:	4501                	li	a0,0
      ea:	3c9000ef          	jal	cb2 <exit>
      exit(1);
      ee:	4505                	li	a0,1
      f0:	3c3000ef          	jal	cb2 <exit>
    close(rcmd->fd);
      f4:	5148                	lw	a0,36(a0)
      f6:	3e5000ef          	jal	cda <close>
    if(open(rcmd->file, rcmd->mode) < 0){
      fa:	508c                	lw	a1,32(s1)
      fc:	6888                	ld	a0,16(s1)
      fe:	3f5000ef          	jal	cf2 <open>
     102:	00054563          	bltz	a0,10c <runcmd+0x7e>
    runcmd(rcmd->cmd);
     106:	6488                	ld	a0,8(s1)
     108:	f87ff0ef          	jal	8e <runcmd>
      fprintf(2, "open %s failed\n", rcmd->file);
     10c:	6890                	ld	a2,16(s1)
     10e:	00001597          	auipc	a1,0x1
     112:	1a258593          	add	a1,a1,418 # 12b0 <malloc+0x118>
     116:	4509                	li	a0,2
     118:	7a3000ef          	jal	10ba <fprintf>
      exit(1);
     11c:	4505                	li	a0,1
     11e:	395000ef          	jal	cb2 <exit>
    if(fork1() == 0)
     122:	f47ff0ef          	jal	68 <fork1>
     126:	e501                	bnez	a0,12e <runcmd+0xa0>
      runcmd(lcmd->left);
     128:	6488                	ld	a0,8(s1)
     12a:	f65ff0ef          	jal	8e <runcmd>
    wait(0);
     12e:	4501                	li	a0,0
     130:	38b000ef          	jal	cba <wait>
    runcmd(lcmd->right);
     134:	6888                	ld	a0,16(s1)
     136:	f59ff0ef          	jal	8e <runcmd>
    if(pipe(p) < 0)
     13a:	fd840513          	add	a0,s0,-40
     13e:	385000ef          	jal	cc2 <pipe>
     142:	02054763          	bltz	a0,170 <runcmd+0xe2>
    if(fork1() == 0){
     146:	f23ff0ef          	jal	68 <fork1>
     14a:	e90d                	bnez	a0,17c <runcmd+0xee>
      close(1);
     14c:	4505                	li	a0,1
     14e:	38d000ef          	jal	cda <close>
      dup(p[1]);
     152:	fdc42503          	lw	a0,-36(s0)
     156:	3d5000ef          	jal	d2a <dup>
      close(p[0]);
     15a:	fd842503          	lw	a0,-40(s0)
     15e:	37d000ef          	jal	cda <close>
      close(p[1]);
     162:	fdc42503          	lw	a0,-36(s0)
     166:	375000ef          	jal	cda <close>
      runcmd(pcmd->left);
     16a:	6488                	ld	a0,8(s1)
     16c:	f23ff0ef          	jal	8e <runcmd>
      panic("pipe");
     170:	00001517          	auipc	a0,0x1
     174:	15050513          	add	a0,a0,336 # 12c0 <malloc+0x128>
     178:	ed3ff0ef          	jal	4a <panic>
    if(fork1() == 0){
     17c:	eedff0ef          	jal	68 <fork1>
     180:	e115                	bnez	a0,1a4 <runcmd+0x116>
      close(0);
     182:	359000ef          	jal	cda <close>
      dup(p[0]);
     186:	fd842503          	lw	a0,-40(s0)
     18a:	3a1000ef          	jal	d2a <dup>
      close(p[0]);
     18e:	fd842503          	lw	a0,-40(s0)
     192:	349000ef          	jal	cda <close>
      close(p[1]);
     196:	fdc42503          	lw	a0,-36(s0)
     19a:	341000ef          	jal	cda <close>
      runcmd(pcmd->right);
     19e:	6888                	ld	a0,16(s1)
     1a0:	eefff0ef          	jal	8e <runcmd>
    close(p[0]);
     1a4:	fd842503          	lw	a0,-40(s0)
     1a8:	333000ef          	jal	cda <close>
    close(p[1]);
     1ac:	fdc42503          	lw	a0,-36(s0)
     1b0:	32b000ef          	jal	cda <close>
    wait(0);
     1b4:	4501                	li	a0,0
     1b6:	305000ef          	jal	cba <wait>
    wait(0);
     1ba:	4501                	li	a0,0
     1bc:	2ff000ef          	jal	cba <wait>
    break;
     1c0:	b725                	j	e8 <runcmd+0x5a>
    if(fork1() == 0)
     1c2:	ea7ff0ef          	jal	68 <fork1>
     1c6:	f20511e3          	bnez	a0,e8 <runcmd+0x5a>
      runcmd(bcmd->cmd);
     1ca:	6488                	ld	a0,8(s1)
     1cc:	ec3ff0ef          	jal	8e <runcmd>

00000000000001d0 <execcmd>:
//PAGEBREAK!
// Constructors

struct cmd*
execcmd(void)
{
     1d0:	1101                	add	sp,sp,-32
     1d2:	ec06                	sd	ra,24(sp)
     1d4:	e822                	sd	s0,16(sp)
     1d6:	e426                	sd	s1,8(sp)
     1d8:	1000                	add	s0,sp,32
  struct execcmd *cmd;

  cmd = malloc(sizeof(*cmd));
     1da:	0a800513          	li	a0,168
     1de:	7bb000ef          	jal	1198 <malloc>
     1e2:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     1e4:	0a800613          	li	a2,168
     1e8:	4581                	li	a1,0
     1ea:	033000ef          	jal	a1c <memset>
  cmd->type = EXEC;
     1ee:	4785                	li	a5,1
     1f0:	c09c                	sw	a5,0(s1)
  return (struct cmd*)cmd;
}
     1f2:	8526                	mv	a0,s1
     1f4:	60e2                	ld	ra,24(sp)
     1f6:	6442                	ld	s0,16(sp)
     1f8:	64a2                	ld	s1,8(sp)
     1fa:	6105                	add	sp,sp,32
     1fc:	8082                	ret

00000000000001fe <redircmd>:

struct cmd*
redircmd(struct cmd *subcmd, char *file, char *efile, int mode, int fd)
{
     1fe:	7139                	add	sp,sp,-64
     200:	fc06                	sd	ra,56(sp)
     202:	f822                	sd	s0,48(sp)
     204:	f426                	sd	s1,40(sp)
     206:	f04a                	sd	s2,32(sp)
     208:	ec4e                	sd	s3,24(sp)
     20a:	e852                	sd	s4,16(sp)
     20c:	e456                	sd	s5,8(sp)
     20e:	e05a                	sd	s6,0(sp)
     210:	0080                	add	s0,sp,64
     212:	8b2a                	mv	s6,a0
     214:	8aae                	mv	s5,a1
     216:	8a32                	mv	s4,a2
     218:	89b6                	mv	s3,a3
     21a:	893a                	mv	s2,a4
  struct redircmd *cmd;

  cmd = malloc(sizeof(*cmd));
     21c:	02800513          	li	a0,40
     220:	779000ef          	jal	1198 <malloc>
     224:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     226:	02800613          	li	a2,40
     22a:	4581                	li	a1,0
     22c:	7f0000ef          	jal	a1c <memset>
  cmd->type = REDIR;
     230:	4789                	li	a5,2
     232:	c09c                	sw	a5,0(s1)
  cmd->cmd = subcmd;
     234:	0164b423          	sd	s6,8(s1)
  cmd->file = file;
     238:	0154b823          	sd	s5,16(s1)
  cmd->efile = efile;
     23c:	0144bc23          	sd	s4,24(s1)
  cmd->mode = mode;
     240:	0334a023          	sw	s3,32(s1)
  cmd->fd = fd;
     244:	0324a223          	sw	s2,36(s1)
  return (struct cmd*)cmd;
}
     248:	8526                	mv	a0,s1
     24a:	70e2                	ld	ra,56(sp)
     24c:	7442                	ld	s0,48(sp)
     24e:	74a2                	ld	s1,40(sp)
     250:	7902                	ld	s2,32(sp)
     252:	69e2                	ld	s3,24(sp)
     254:	6a42                	ld	s4,16(sp)
     256:	6aa2                	ld	s5,8(sp)
     258:	6b02                	ld	s6,0(sp)
     25a:	6121                	add	sp,sp,64
     25c:	8082                	ret

000000000000025e <pipecmd>:

struct cmd*
pipecmd(struct cmd *left, struct cmd *right)
{
     25e:	7179                	add	sp,sp,-48
     260:	f406                	sd	ra,40(sp)
     262:	f022                	sd	s0,32(sp)
     264:	ec26                	sd	s1,24(sp)
     266:	e84a                	sd	s2,16(sp)
     268:	e44e                	sd	s3,8(sp)
     26a:	1800                	add	s0,sp,48
     26c:	89aa                	mv	s3,a0
     26e:	892e                	mv	s2,a1
  struct pipecmd *cmd;

  cmd = malloc(sizeof(*cmd));
     270:	4561                	li	a0,24
     272:	727000ef          	jal	1198 <malloc>
     276:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     278:	4661                	li	a2,24
     27a:	4581                	li	a1,0
     27c:	7a0000ef          	jal	a1c <memset>
  cmd->type = PIPE;
     280:	478d                	li	a5,3
     282:	c09c                	sw	a5,0(s1)
  cmd->left = left;
     284:	0134b423          	sd	s3,8(s1)
  cmd->right = right;
     288:	0124b823          	sd	s2,16(s1)
  return (struct cmd*)cmd;
}
     28c:	8526                	mv	a0,s1
     28e:	70a2                	ld	ra,40(sp)
     290:	7402                	ld	s0,32(sp)
     292:	64e2                	ld	s1,24(sp)
     294:	6942                	ld	s2,16(sp)
     296:	69a2                	ld	s3,8(sp)
     298:	6145                	add	sp,sp,48
     29a:	8082                	ret

000000000000029c <listcmd>:

struct cmd*
listcmd(struct cmd *left, struct cmd *right)
{
     29c:	7179                	add	sp,sp,-48
     29e:	f406                	sd	ra,40(sp)
     2a0:	f022                	sd	s0,32(sp)
     2a2:	ec26                	sd	s1,24(sp)
     2a4:	e84a                	sd	s2,16(sp)
     2a6:	e44e                	sd	s3,8(sp)
     2a8:	1800                	add	s0,sp,48
     2aa:	89aa                	mv	s3,a0
     2ac:	892e                	mv	s2,a1
  struct listcmd *cmd;

  cmd = malloc(sizeof(*cmd));
     2ae:	4561                	li	a0,24
     2b0:	6e9000ef          	jal	1198 <malloc>
     2b4:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     2b6:	4661                	li	a2,24
     2b8:	4581                	li	a1,0
     2ba:	762000ef          	jal	a1c <memset>
  cmd->type = LIST;
     2be:	4791                	li	a5,4
     2c0:	c09c                	sw	a5,0(s1)
  cmd->left = left;
     2c2:	0134b423          	sd	s3,8(s1)
  cmd->right = right;
     2c6:	0124b823          	sd	s2,16(s1)
  return (struct cmd*)cmd;
}
     2ca:	8526                	mv	a0,s1
     2cc:	70a2                	ld	ra,40(sp)
     2ce:	7402                	ld	s0,32(sp)
     2d0:	64e2                	ld	s1,24(sp)
     2d2:	6942                	ld	s2,16(sp)
     2d4:	69a2                	ld	s3,8(sp)
     2d6:	6145                	add	sp,sp,48
     2d8:	8082                	ret

00000000000002da <backcmd>:

struct cmd*
backcmd(struct cmd *subcmd)
{
     2da:	1101                	add	sp,sp,-32
     2dc:	ec06                	sd	ra,24(sp)
     2de:	e822                	sd	s0,16(sp)
     2e0:	e426                	sd	s1,8(sp)
     2e2:	e04a                	sd	s2,0(sp)
     2e4:	1000                	add	s0,sp,32
     2e6:	892a                	mv	s2,a0
  struct backcmd *cmd;

  cmd = malloc(sizeof(*cmd));
     2e8:	4541                	li	a0,16
     2ea:	6af000ef          	jal	1198 <malloc>
     2ee:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     2f0:	4641                	li	a2,16
     2f2:	4581                	li	a1,0
     2f4:	728000ef          	jal	a1c <memset>
  cmd->type = BACK;
     2f8:	4795                	li	a5,5
     2fa:	c09c                	sw	a5,0(s1)
  cmd->cmd = subcmd;
     2fc:	0124b423          	sd	s2,8(s1)
  return (struct cmd*)cmd;
}
     300:	8526                	mv	a0,s1
     302:	60e2                	ld	ra,24(sp)
     304:	6442                	ld	s0,16(sp)
     306:	64a2                	ld	s1,8(sp)
     308:	6902                	ld	s2,0(sp)
     30a:	6105                	add	sp,sp,32
     30c:	8082                	ret

000000000000030e <gettoken>:
char whitespace[] = " \t\r\n\v";
char symbols[] = "<|>&;()";

int
gettoken(char **ps, char *es, char **q, char **eq)
{
     30e:	7139                	add	sp,sp,-64
     310:	fc06                	sd	ra,56(sp)
     312:	f822                	sd	s0,48(sp)
     314:	f426                	sd	s1,40(sp)
     316:	f04a                	sd	s2,32(sp)
     318:	ec4e                	sd	s3,24(sp)
     31a:	e852                	sd	s4,16(sp)
     31c:	e456                	sd	s5,8(sp)
     31e:	e05a                	sd	s6,0(sp)
     320:	0080                	add	s0,sp,64
     322:	8a2a                	mv	s4,a0
     324:	892e                	mv	s2,a1
     326:	8ab2                	mv	s5,a2
     328:	8b36                	mv	s6,a3
  char *s;
  int ret;

  s = *ps;
     32a:	6104                	ld	s1,0(a0)
  while(s < es && strchr(whitespace, *s))
     32c:	00002997          	auipc	s3,0x2
     330:	cdc98993          	add	s3,s3,-804 # 2008 <whitespace>
     334:	00b4fc63          	bgeu	s1,a1,34c <gettoken+0x3e>
     338:	0004c583          	lbu	a1,0(s1)
     33c:	854e                	mv	a0,s3
     33e:	700000ef          	jal	a3e <strchr>
     342:	c509                	beqz	a0,34c <gettoken+0x3e>
    s++;
     344:	0485                	add	s1,s1,1
  while(s < es && strchr(whitespace, *s))
     346:	fe9919e3          	bne	s2,s1,338 <gettoken+0x2a>
    s++;
     34a:	84ca                	mv	s1,s2
  if(q)
     34c:	000a8463          	beqz	s5,354 <gettoken+0x46>
    *q = s;
     350:	009ab023          	sd	s1,0(s5)
  ret = *s;
     354:	0004c783          	lbu	a5,0(s1)
     358:	00078a9b          	sext.w	s5,a5
  switch(*s){
     35c:	03c00713          	li	a4,60
     360:	06f76463          	bltu	a4,a5,3c8 <gettoken+0xba>
     364:	03a00713          	li	a4,58
     368:	00f76e63          	bltu	a4,a5,384 <gettoken+0x76>
     36c:	cf89                	beqz	a5,386 <gettoken+0x78>
     36e:	02600713          	li	a4,38
     372:	00e78963          	beq	a5,a4,384 <gettoken+0x76>
     376:	fd87879b          	addw	a5,a5,-40
     37a:	0ff7f793          	zext.b	a5,a5
     37e:	4705                	li	a4,1
     380:	06f76b63          	bltu	a4,a5,3f6 <gettoken+0xe8>
  case '(':
  case ')':
  case ';':
  case '&':
  case '<':
    s++;
     384:	0485                	add	s1,s1,1
    ret = 'a';
    while(s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
      s++;
    break;
  }
  if(eq)
     386:	000b0463          	beqz	s6,38e <gettoken+0x80>
    *eq = s;
     38a:	009b3023          	sd	s1,0(s6)

  while(s < es && strchr(whitespace, *s))
     38e:	00002997          	auipc	s3,0x2
     392:	c7a98993          	add	s3,s3,-902 # 2008 <whitespace>
     396:	0124fc63          	bgeu	s1,s2,3ae <gettoken+0xa0>
     39a:	0004c583          	lbu	a1,0(s1)
     39e:	854e                	mv	a0,s3
     3a0:	69e000ef          	jal	a3e <strchr>
     3a4:	c509                	beqz	a0,3ae <gettoken+0xa0>
    s++;
     3a6:	0485                	add	s1,s1,1
  while(s < es && strchr(whitespace, *s))
     3a8:	fe9919e3          	bne	s2,s1,39a <gettoken+0x8c>
    s++;
     3ac:	84ca                	mv	s1,s2
  *ps = s;
     3ae:	009a3023          	sd	s1,0(s4)
  return ret;
}
     3b2:	8556                	mv	a0,s5
     3b4:	70e2                	ld	ra,56(sp)
     3b6:	7442                	ld	s0,48(sp)
     3b8:	74a2                	ld	s1,40(sp)
     3ba:	7902                	ld	s2,32(sp)
     3bc:	69e2                	ld	s3,24(sp)
     3be:	6a42                	ld	s4,16(sp)
     3c0:	6aa2                	ld	s5,8(sp)
     3c2:	6b02                	ld	s6,0(sp)
     3c4:	6121                	add	sp,sp,64
     3c6:	8082                	ret
  switch(*s){
     3c8:	03e00713          	li	a4,62
     3cc:	02e79163          	bne	a5,a4,3ee <gettoken+0xe0>
    s++;
     3d0:	00148693          	add	a3,s1,1
    if(*s == '>'){
     3d4:	0014c703          	lbu	a4,1(s1)
     3d8:	03e00793          	li	a5,62
      s++;
     3dc:	0489                	add	s1,s1,2
      ret = '+';
     3de:	02b00a93          	li	s5,43
    if(*s == '>'){
     3e2:	faf702e3          	beq	a4,a5,386 <gettoken+0x78>
    s++;
     3e6:	84b6                	mv	s1,a3
  ret = *s;
     3e8:	03e00a93          	li	s5,62
     3ec:	bf69                	j	386 <gettoken+0x78>
  switch(*s){
     3ee:	07c00713          	li	a4,124
     3f2:	f8e789e3          	beq	a5,a4,384 <gettoken+0x76>
    while(s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
     3f6:	00002997          	auipc	s3,0x2
     3fa:	c1298993          	add	s3,s3,-1006 # 2008 <whitespace>
     3fe:	00002a97          	auipc	s5,0x2
     402:	c02a8a93          	add	s5,s5,-1022 # 2000 <symbols>
     406:	0324fd63          	bgeu	s1,s2,440 <gettoken+0x132>
     40a:	0004c583          	lbu	a1,0(s1)
     40e:	854e                	mv	a0,s3
     410:	62e000ef          	jal	a3e <strchr>
     414:	e11d                	bnez	a0,43a <gettoken+0x12c>
     416:	0004c583          	lbu	a1,0(s1)
     41a:	8556                	mv	a0,s5
     41c:	622000ef          	jal	a3e <strchr>
     420:	e911                	bnez	a0,434 <gettoken+0x126>
      s++;
     422:	0485                	add	s1,s1,1
    while(s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
     424:	fe9913e3          	bne	s2,s1,40a <gettoken+0xfc>
      s++;
     428:	84ca                	mv	s1,s2
    ret = 'a';
     42a:	06100a93          	li	s5,97
  if(eq)
     42e:	f40b1ee3          	bnez	s6,38a <gettoken+0x7c>
     432:	bfb5                	j	3ae <gettoken+0xa0>
    ret = 'a';
     434:	06100a93          	li	s5,97
     438:	b7b9                	j	386 <gettoken+0x78>
     43a:	06100a93          	li	s5,97
     43e:	b7a1                	j	386 <gettoken+0x78>
     440:	06100a93          	li	s5,97
  if(eq)
     444:	f40b13e3          	bnez	s6,38a <gettoken+0x7c>
     448:	b79d                	j	3ae <gettoken+0xa0>

000000000000044a <peek>:

int
peek(char **ps, char *es, char *toks)
{
     44a:	7139                	add	sp,sp,-64
     44c:	fc06                	sd	ra,56(sp)
     44e:	f822                	sd	s0,48(sp)
     450:	f426                	sd	s1,40(sp)
     452:	f04a                	sd	s2,32(sp)
     454:	ec4e                	sd	s3,24(sp)
     456:	e852                	sd	s4,16(sp)
     458:	e456                	sd	s5,8(sp)
     45a:	0080                	add	s0,sp,64
     45c:	8a2a                	mv	s4,a0
     45e:	892e                	mv	s2,a1
     460:	8ab2                	mv	s5,a2
  char *s;

  s = *ps;
     462:	6104                	ld	s1,0(a0)
  while(s < es && strchr(whitespace, *s))
     464:	00002997          	auipc	s3,0x2
     468:	ba498993          	add	s3,s3,-1116 # 2008 <whitespace>
     46c:	00b4fc63          	bgeu	s1,a1,484 <peek+0x3a>
     470:	0004c583          	lbu	a1,0(s1)
     474:	854e                	mv	a0,s3
     476:	5c8000ef          	jal	a3e <strchr>
     47a:	c509                	beqz	a0,484 <peek+0x3a>
    s++;
     47c:	0485                	add	s1,s1,1
  while(s < es && strchr(whitespace, *s))
     47e:	fe9919e3          	bne	s2,s1,470 <peek+0x26>
    s++;
     482:	84ca                	mv	s1,s2
  *ps = s;
     484:	009a3023          	sd	s1,0(s4)
  return *s && strchr(toks, *s);
     488:	0004c583          	lbu	a1,0(s1)
     48c:	4501                	li	a0,0
     48e:	e991                	bnez	a1,4a2 <peek+0x58>
}
     490:	70e2                	ld	ra,56(sp)
     492:	7442                	ld	s0,48(sp)
     494:	74a2                	ld	s1,40(sp)
     496:	7902                	ld	s2,32(sp)
     498:	69e2                	ld	s3,24(sp)
     49a:	6a42                	ld	s4,16(sp)
     49c:	6aa2                	ld	s5,8(sp)
     49e:	6121                	add	sp,sp,64
     4a0:	8082                	ret
  return *s && strchr(toks, *s);
     4a2:	8556                	mv	a0,s5
     4a4:	59a000ef          	jal	a3e <strchr>
     4a8:	00a03533          	snez	a0,a0
     4ac:	b7d5                	j	490 <peek+0x46>

00000000000004ae <parseredirs>:
  return cmd;
}

struct cmd*
parseredirs(struct cmd *cmd, char **ps, char *es)
{
     4ae:	7159                	add	sp,sp,-112
     4b0:	f486                	sd	ra,104(sp)
     4b2:	f0a2                	sd	s0,96(sp)
     4b4:	eca6                	sd	s1,88(sp)
     4b6:	e8ca                	sd	s2,80(sp)
     4b8:	e4ce                	sd	s3,72(sp)
     4ba:	e0d2                	sd	s4,64(sp)
     4bc:	fc56                	sd	s5,56(sp)
     4be:	f85a                	sd	s6,48(sp)
     4c0:	f45e                	sd	s7,40(sp)
     4c2:	f062                	sd	s8,32(sp)
     4c4:	ec66                	sd	s9,24(sp)
     4c6:	1880                	add	s0,sp,112
     4c8:	8a2a                	mv	s4,a0
     4ca:	89ae                	mv	s3,a1
     4cc:	8932                	mv	s2,a2
  int tok;
  char *q, *eq;

  while(peek(ps, es, "<>")){
     4ce:	00001b97          	auipc	s7,0x1
     4d2:	e1ab8b93          	add	s7,s7,-486 # 12e8 <malloc+0x150>
    tok = gettoken(ps, es, 0, 0);
    if(gettoken(ps, es, &q, &eq) != 'a')
     4d6:	06100c13          	li	s8,97
      panic("missing file for redirection");
    switch(tok){
     4da:	03c00c93          	li	s9,60
  while(peek(ps, es, "<>")){
     4de:	a00d                	j	500 <parseredirs+0x52>
      panic("missing file for redirection");
     4e0:	00001517          	auipc	a0,0x1
     4e4:	de850513          	add	a0,a0,-536 # 12c8 <malloc+0x130>
     4e8:	b63ff0ef          	jal	4a <panic>
    case '<':
      cmd = redircmd(cmd, q, eq, O_RDONLY, 0);
     4ec:	4701                	li	a4,0
     4ee:	4681                	li	a3,0
     4f0:	f9043603          	ld	a2,-112(s0)
     4f4:	f9843583          	ld	a1,-104(s0)
     4f8:	8552                	mv	a0,s4
     4fa:	d05ff0ef          	jal	1fe <redircmd>
     4fe:	8a2a                	mv	s4,a0
    switch(tok){
     500:	03e00b13          	li	s6,62
     504:	02b00a93          	li	s5,43
  while(peek(ps, es, "<>")){
     508:	865e                	mv	a2,s7
     50a:	85ca                	mv	a1,s2
     50c:	854e                	mv	a0,s3
     50e:	f3dff0ef          	jal	44a <peek>
     512:	c125                	beqz	a0,572 <parseredirs+0xc4>
    tok = gettoken(ps, es, 0, 0);
     514:	4681                	li	a3,0
     516:	4601                	li	a2,0
     518:	85ca                	mv	a1,s2
     51a:	854e                	mv	a0,s3
     51c:	df3ff0ef          	jal	30e <gettoken>
     520:	84aa                	mv	s1,a0
    if(gettoken(ps, es, &q, &eq) != 'a')
     522:	f9040693          	add	a3,s0,-112
     526:	f9840613          	add	a2,s0,-104
     52a:	85ca                	mv	a1,s2
     52c:	854e                	mv	a0,s3
     52e:	de1ff0ef          	jal	30e <gettoken>
     532:	fb8517e3          	bne	a0,s8,4e0 <parseredirs+0x32>
    switch(tok){
     536:	fb948be3          	beq	s1,s9,4ec <parseredirs+0x3e>
     53a:	03648063          	beq	s1,s6,55a <parseredirs+0xac>
     53e:	fd5495e3          	bne	s1,s5,508 <parseredirs+0x5a>
      break;
    case '>':
      cmd = redircmd(cmd, q, eq, O_WRONLY|O_CREATE|O_TRUNC, 1);
      break;
    case '+':  // >>
      cmd = redircmd(cmd, q, eq, O_WRONLY|O_CREATE, 1);
     542:	4705                	li	a4,1
     544:	20100693          	li	a3,513
     548:	f9043603          	ld	a2,-112(s0)
     54c:	f9843583          	ld	a1,-104(s0)
     550:	8552                	mv	a0,s4
     552:	cadff0ef          	jal	1fe <redircmd>
     556:	8a2a                	mv	s4,a0
      break;
     558:	b765                	j	500 <parseredirs+0x52>
      cmd = redircmd(cmd, q, eq, O_WRONLY|O_CREATE|O_TRUNC, 1);
     55a:	4705                	li	a4,1
     55c:	60100693          	li	a3,1537
     560:	f9043603          	ld	a2,-112(s0)
     564:	f9843583          	ld	a1,-104(s0)
     568:	8552                	mv	a0,s4
     56a:	c95ff0ef          	jal	1fe <redircmd>
     56e:	8a2a                	mv	s4,a0
      break;
     570:	bf41                	j	500 <parseredirs+0x52>
    }
  }
  return cmd;
}
     572:	8552                	mv	a0,s4
     574:	70a6                	ld	ra,104(sp)
     576:	7406                	ld	s0,96(sp)
     578:	64e6                	ld	s1,88(sp)
     57a:	6946                	ld	s2,80(sp)
     57c:	69a6                	ld	s3,72(sp)
     57e:	6a06                	ld	s4,64(sp)
     580:	7ae2                	ld	s5,56(sp)
     582:	7b42                	ld	s6,48(sp)
     584:	7ba2                	ld	s7,40(sp)
     586:	7c02                	ld	s8,32(sp)
     588:	6ce2                	ld	s9,24(sp)
     58a:	6165                	add	sp,sp,112
     58c:	8082                	ret

000000000000058e <parseexec>:
  return cmd;
}

struct cmd*
parseexec(char **ps, char *es)
{
     58e:	7159                	add	sp,sp,-112
     590:	f486                	sd	ra,104(sp)
     592:	f0a2                	sd	s0,96(sp)
     594:	eca6                	sd	s1,88(sp)
     596:	e8ca                	sd	s2,80(sp)
     598:	e4ce                	sd	s3,72(sp)
     59a:	e0d2                	sd	s4,64(sp)
     59c:	fc56                	sd	s5,56(sp)
     59e:	f85a                	sd	s6,48(sp)
     5a0:	f45e                	sd	s7,40(sp)
     5a2:	f062                	sd	s8,32(sp)
     5a4:	ec66                	sd	s9,24(sp)
     5a6:	1880                	add	s0,sp,112
     5a8:	8a2a                	mv	s4,a0
     5aa:	8aae                	mv	s5,a1
  char *q, *eq;
  int tok, argc;
  struct execcmd *cmd;
  struct cmd *ret;

  if(peek(ps, es, "("))
     5ac:	00001617          	auipc	a2,0x1
     5b0:	d4460613          	add	a2,a2,-700 # 12f0 <malloc+0x158>
     5b4:	e97ff0ef          	jal	44a <peek>
     5b8:	e505                	bnez	a0,5e0 <parseexec+0x52>
     5ba:	89aa                	mv	s3,a0
    return parseblock(ps, es);

  ret = execcmd();
     5bc:	c15ff0ef          	jal	1d0 <execcmd>
     5c0:	8c2a                	mv	s8,a0
  cmd = (struct execcmd*)ret;

  argc = 0;
  ret = parseredirs(ret, ps, es);
     5c2:	8656                	mv	a2,s5
     5c4:	85d2                	mv	a1,s4
     5c6:	ee9ff0ef          	jal	4ae <parseredirs>
     5ca:	84aa                	mv	s1,a0
  while(!peek(ps, es, "|)&;")){
     5cc:	008c0913          	add	s2,s8,8
     5d0:	00001b17          	auipc	s6,0x1
     5d4:	d40b0b13          	add	s6,s6,-704 # 1310 <malloc+0x178>
    if((tok=gettoken(ps, es, &q, &eq)) == 0)
      break;
    if(tok != 'a')
     5d8:	06100c93          	li	s9,97
      panic("syntax");
    cmd->argv[argc] = q;
    cmd->eargv[argc] = eq;
    argc++;
    if(argc >= MAXARGS)
     5dc:	4ba9                	li	s7,10
  while(!peek(ps, es, "|)&;")){
     5de:	a081                	j	61e <parseexec+0x90>
    return parseblock(ps, es);
     5e0:	85d6                	mv	a1,s5
     5e2:	8552                	mv	a0,s4
     5e4:	170000ef          	jal	754 <parseblock>
     5e8:	84aa                	mv	s1,a0
    ret = parseredirs(ret, ps, es);
  }
  cmd->argv[argc] = 0;
  cmd->eargv[argc] = 0;
  return ret;
}
     5ea:	8526                	mv	a0,s1
     5ec:	70a6                	ld	ra,104(sp)
     5ee:	7406                	ld	s0,96(sp)
     5f0:	64e6                	ld	s1,88(sp)
     5f2:	6946                	ld	s2,80(sp)
     5f4:	69a6                	ld	s3,72(sp)
     5f6:	6a06                	ld	s4,64(sp)
     5f8:	7ae2                	ld	s5,56(sp)
     5fa:	7b42                	ld	s6,48(sp)
     5fc:	7ba2                	ld	s7,40(sp)
     5fe:	7c02                	ld	s8,32(sp)
     600:	6ce2                	ld	s9,24(sp)
     602:	6165                	add	sp,sp,112
     604:	8082                	ret
      panic("syntax");
     606:	00001517          	auipc	a0,0x1
     60a:	cf250513          	add	a0,a0,-782 # 12f8 <malloc+0x160>
     60e:	a3dff0ef          	jal	4a <panic>
    ret = parseredirs(ret, ps, es);
     612:	8656                	mv	a2,s5
     614:	85d2                	mv	a1,s4
     616:	8526                	mv	a0,s1
     618:	e97ff0ef          	jal	4ae <parseredirs>
     61c:	84aa                	mv	s1,a0
  while(!peek(ps, es, "|)&;")){
     61e:	865a                	mv	a2,s6
     620:	85d6                	mv	a1,s5
     622:	8552                	mv	a0,s4
     624:	e27ff0ef          	jal	44a <peek>
     628:	ed15                	bnez	a0,664 <parseexec+0xd6>
    if((tok=gettoken(ps, es, &q, &eq)) == 0)
     62a:	f9040693          	add	a3,s0,-112
     62e:	f9840613          	add	a2,s0,-104
     632:	85d6                	mv	a1,s5
     634:	8552                	mv	a0,s4
     636:	cd9ff0ef          	jal	30e <gettoken>
     63a:	c50d                	beqz	a0,664 <parseexec+0xd6>
    if(tok != 'a')
     63c:	fd9515e3          	bne	a0,s9,606 <parseexec+0x78>
    cmd->argv[argc] = q;
     640:	f9843783          	ld	a5,-104(s0)
     644:	00f93023          	sd	a5,0(s2)
    cmd->eargv[argc] = eq;
     648:	f9043783          	ld	a5,-112(s0)
     64c:	04f93823          	sd	a5,80(s2)
    argc++;
     650:	2985                	addw	s3,s3,1
    if(argc >= MAXARGS)
     652:	0921                	add	s2,s2,8
     654:	fb799fe3          	bne	s3,s7,612 <parseexec+0x84>
      panic("too many args");
     658:	00001517          	auipc	a0,0x1
     65c:	ca850513          	add	a0,a0,-856 # 1300 <malloc+0x168>
     660:	9ebff0ef          	jal	4a <panic>
  cmd->argv[argc] = 0;
     664:	098e                	sll	s3,s3,0x3
     666:	9c4e                	add	s8,s8,s3
     668:	000c3423          	sd	zero,8(s8)
  cmd->eargv[argc] = 0;
     66c:	040c3c23          	sd	zero,88(s8)
  return ret;
     670:	bfad                	j	5ea <parseexec+0x5c>

0000000000000672 <parsepipe>:
{
     672:	7179                	add	sp,sp,-48
     674:	f406                	sd	ra,40(sp)
     676:	f022                	sd	s0,32(sp)
     678:	ec26                	sd	s1,24(sp)
     67a:	e84a                	sd	s2,16(sp)
     67c:	e44e                	sd	s3,8(sp)
     67e:	1800                	add	s0,sp,48
     680:	892a                	mv	s2,a0
     682:	89ae                	mv	s3,a1
  cmd = parseexec(ps, es);
     684:	f0bff0ef          	jal	58e <parseexec>
     688:	84aa                	mv	s1,a0
  if(peek(ps, es, "|")){
     68a:	00001617          	auipc	a2,0x1
     68e:	c8e60613          	add	a2,a2,-882 # 1318 <malloc+0x180>
     692:	85ce                	mv	a1,s3
     694:	854a                	mv	a0,s2
     696:	db5ff0ef          	jal	44a <peek>
     69a:	e909                	bnez	a0,6ac <parsepipe+0x3a>
}
     69c:	8526                	mv	a0,s1
     69e:	70a2                	ld	ra,40(sp)
     6a0:	7402                	ld	s0,32(sp)
     6a2:	64e2                	ld	s1,24(sp)
     6a4:	6942                	ld	s2,16(sp)
     6a6:	69a2                	ld	s3,8(sp)
     6a8:	6145                	add	sp,sp,48
     6aa:	8082                	ret
    gettoken(ps, es, 0, 0);
     6ac:	4681                	li	a3,0
     6ae:	4601                	li	a2,0
     6b0:	85ce                	mv	a1,s3
     6b2:	854a                	mv	a0,s2
     6b4:	c5bff0ef          	jal	30e <gettoken>
    cmd = pipecmd(cmd, parsepipe(ps, es));
     6b8:	85ce                	mv	a1,s3
     6ba:	854a                	mv	a0,s2
     6bc:	fb7ff0ef          	jal	672 <parsepipe>
     6c0:	85aa                	mv	a1,a0
     6c2:	8526                	mv	a0,s1
     6c4:	b9bff0ef          	jal	25e <pipecmd>
     6c8:	84aa                	mv	s1,a0
  return cmd;
     6ca:	bfc9                	j	69c <parsepipe+0x2a>

00000000000006cc <parseline>:
{
     6cc:	7179                	add	sp,sp,-48
     6ce:	f406                	sd	ra,40(sp)
     6d0:	f022                	sd	s0,32(sp)
     6d2:	ec26                	sd	s1,24(sp)
     6d4:	e84a                	sd	s2,16(sp)
     6d6:	e44e                	sd	s3,8(sp)
     6d8:	e052                	sd	s4,0(sp)
     6da:	1800                	add	s0,sp,48
     6dc:	892a                	mv	s2,a0
     6de:	89ae                	mv	s3,a1
  cmd = parsepipe(ps, es);
     6e0:	f93ff0ef          	jal	672 <parsepipe>
     6e4:	84aa                	mv	s1,a0
  while(peek(ps, es, "&")){
     6e6:	00001a17          	auipc	s4,0x1
     6ea:	c3aa0a13          	add	s4,s4,-966 # 1320 <malloc+0x188>
     6ee:	a819                	j	704 <parseline+0x38>
    gettoken(ps, es, 0, 0);
     6f0:	4681                	li	a3,0
     6f2:	4601                	li	a2,0
     6f4:	85ce                	mv	a1,s3
     6f6:	854a                	mv	a0,s2
     6f8:	c17ff0ef          	jal	30e <gettoken>
    cmd = backcmd(cmd);
     6fc:	8526                	mv	a0,s1
     6fe:	bddff0ef          	jal	2da <backcmd>
     702:	84aa                	mv	s1,a0
  while(peek(ps, es, "&")){
     704:	8652                	mv	a2,s4
     706:	85ce                	mv	a1,s3
     708:	854a                	mv	a0,s2
     70a:	d41ff0ef          	jal	44a <peek>
     70e:	f16d                	bnez	a0,6f0 <parseline+0x24>
  if(peek(ps, es, ";")){
     710:	00001617          	auipc	a2,0x1
     714:	c1860613          	add	a2,a2,-1000 # 1328 <malloc+0x190>
     718:	85ce                	mv	a1,s3
     71a:	854a                	mv	a0,s2
     71c:	d2fff0ef          	jal	44a <peek>
     720:	e911                	bnez	a0,734 <parseline+0x68>
}
     722:	8526                	mv	a0,s1
     724:	70a2                	ld	ra,40(sp)
     726:	7402                	ld	s0,32(sp)
     728:	64e2                	ld	s1,24(sp)
     72a:	6942                	ld	s2,16(sp)
     72c:	69a2                	ld	s3,8(sp)
     72e:	6a02                	ld	s4,0(sp)
     730:	6145                	add	sp,sp,48
     732:	8082                	ret
    gettoken(ps, es, 0, 0);
     734:	4681                	li	a3,0
     736:	4601                	li	a2,0
     738:	85ce                	mv	a1,s3
     73a:	854a                	mv	a0,s2
     73c:	bd3ff0ef          	jal	30e <gettoken>
    cmd = listcmd(cmd, parseline(ps, es));
     740:	85ce                	mv	a1,s3
     742:	854a                	mv	a0,s2
     744:	f89ff0ef          	jal	6cc <parseline>
     748:	85aa                	mv	a1,a0
     74a:	8526                	mv	a0,s1
     74c:	b51ff0ef          	jal	29c <listcmd>
     750:	84aa                	mv	s1,a0
  return cmd;
     752:	bfc1                	j	722 <parseline+0x56>

0000000000000754 <parseblock>:
{
     754:	7179                	add	sp,sp,-48
     756:	f406                	sd	ra,40(sp)
     758:	f022                	sd	s0,32(sp)
     75a:	ec26                	sd	s1,24(sp)
     75c:	e84a                	sd	s2,16(sp)
     75e:	e44e                	sd	s3,8(sp)
     760:	1800                	add	s0,sp,48
     762:	84aa                	mv	s1,a0
     764:	892e                	mv	s2,a1
  if(!peek(ps, es, "("))
     766:	00001617          	auipc	a2,0x1
     76a:	b8a60613          	add	a2,a2,-1142 # 12f0 <malloc+0x158>
     76e:	cddff0ef          	jal	44a <peek>
     772:	c539                	beqz	a0,7c0 <parseblock+0x6c>
  gettoken(ps, es, 0, 0);
     774:	4681                	li	a3,0
     776:	4601                	li	a2,0
     778:	85ca                	mv	a1,s2
     77a:	8526                	mv	a0,s1
     77c:	b93ff0ef          	jal	30e <gettoken>
  cmd = parseline(ps, es);
     780:	85ca                	mv	a1,s2
     782:	8526                	mv	a0,s1
     784:	f49ff0ef          	jal	6cc <parseline>
     788:	89aa                	mv	s3,a0
  if(!peek(ps, es, ")"))
     78a:	00001617          	auipc	a2,0x1
     78e:	bb660613          	add	a2,a2,-1098 # 1340 <malloc+0x1a8>
     792:	85ca                	mv	a1,s2
     794:	8526                	mv	a0,s1
     796:	cb5ff0ef          	jal	44a <peek>
     79a:	c90d                	beqz	a0,7cc <parseblock+0x78>
  gettoken(ps, es, 0, 0);
     79c:	4681                	li	a3,0
     79e:	4601                	li	a2,0
     7a0:	85ca                	mv	a1,s2
     7a2:	8526                	mv	a0,s1
     7a4:	b6bff0ef          	jal	30e <gettoken>
  cmd = parseredirs(cmd, ps, es);
     7a8:	864a                	mv	a2,s2
     7aa:	85a6                	mv	a1,s1
     7ac:	854e                	mv	a0,s3
     7ae:	d01ff0ef          	jal	4ae <parseredirs>
}
     7b2:	70a2                	ld	ra,40(sp)
     7b4:	7402                	ld	s0,32(sp)
     7b6:	64e2                	ld	s1,24(sp)
     7b8:	6942                	ld	s2,16(sp)
     7ba:	69a2                	ld	s3,8(sp)
     7bc:	6145                	add	sp,sp,48
     7be:	8082                	ret
    panic("parseblock");
     7c0:	00001517          	auipc	a0,0x1
     7c4:	b7050513          	add	a0,a0,-1168 # 1330 <malloc+0x198>
     7c8:	883ff0ef          	jal	4a <panic>
    panic("syntax - missing )");
     7cc:	00001517          	auipc	a0,0x1
     7d0:	b7c50513          	add	a0,a0,-1156 # 1348 <malloc+0x1b0>
     7d4:	877ff0ef          	jal	4a <panic>

00000000000007d8 <nulterminate>:

// NUL-terminate all the counted strings.
struct cmd*
nulterminate(struct cmd *cmd)
{
     7d8:	1101                	add	sp,sp,-32
     7da:	ec06                	sd	ra,24(sp)
     7dc:	e822                	sd	s0,16(sp)
     7de:	e426                	sd	s1,8(sp)
     7e0:	1000                	add	s0,sp,32
     7e2:	84aa                	mv	s1,a0
  struct execcmd *ecmd;
  struct listcmd *lcmd;
  struct pipecmd *pcmd;
  struct redircmd *rcmd;

  if(cmd == 0)
     7e4:	c131                	beqz	a0,828 <nulterminate+0x50>
    return 0;

  switch(cmd->type){
     7e6:	4118                	lw	a4,0(a0)
     7e8:	4795                	li	a5,5
     7ea:	02e7ef63          	bltu	a5,a4,828 <nulterminate+0x50>
     7ee:	00056783          	lwu	a5,0(a0)
     7f2:	078a                	sll	a5,a5,0x2
     7f4:	00001717          	auipc	a4,0x1
     7f8:	bb470713          	add	a4,a4,-1100 # 13a8 <malloc+0x210>
     7fc:	97ba                	add	a5,a5,a4
     7fe:	439c                	lw	a5,0(a5)
     800:	97ba                	add	a5,a5,a4
     802:	8782                	jr	a5
  case EXEC:
    ecmd = (struct execcmd*)cmd;
    for(i=0; ecmd->argv[i]; i++)
     804:	651c                	ld	a5,8(a0)
     806:	c38d                	beqz	a5,828 <nulterminate+0x50>
     808:	01050793          	add	a5,a0,16
      *ecmd->eargv[i] = 0;
     80c:	67b8                	ld	a4,72(a5)
     80e:	00070023          	sb	zero,0(a4)
    for(i=0; ecmd->argv[i]; i++)
     812:	07a1                	add	a5,a5,8
     814:	ff87b703          	ld	a4,-8(a5)
     818:	fb75                	bnez	a4,80c <nulterminate+0x34>
     81a:	a039                	j	828 <nulterminate+0x50>
    break;

  case REDIR:
    rcmd = (struct redircmd*)cmd;
    nulterminate(rcmd->cmd);
     81c:	6508                	ld	a0,8(a0)
     81e:	fbbff0ef          	jal	7d8 <nulterminate>
    *rcmd->efile = 0;
     822:	6c9c                	ld	a5,24(s1)
     824:	00078023          	sb	zero,0(a5)
    bcmd = (struct backcmd*)cmd;
    nulterminate(bcmd->cmd);
    break;
  }
  return cmd;
}
     828:	8526                	mv	a0,s1
     82a:	60e2                	ld	ra,24(sp)
     82c:	6442                	ld	s0,16(sp)
     82e:	64a2                	ld	s1,8(sp)
     830:	6105                	add	sp,sp,32
     832:	8082                	ret
    nulterminate(pcmd->left);
     834:	6508                	ld	a0,8(a0)
     836:	fa3ff0ef          	jal	7d8 <nulterminate>
    nulterminate(pcmd->right);
     83a:	6888                	ld	a0,16(s1)
     83c:	f9dff0ef          	jal	7d8 <nulterminate>
    break;
     840:	b7e5                	j	828 <nulterminate+0x50>
    nulterminate(lcmd->left);
     842:	6508                	ld	a0,8(a0)
     844:	f95ff0ef          	jal	7d8 <nulterminate>
    nulterminate(lcmd->right);
     848:	6888                	ld	a0,16(s1)
     84a:	f8fff0ef          	jal	7d8 <nulterminate>
    break;
     84e:	bfe9                	j	828 <nulterminate+0x50>
    nulterminate(bcmd->cmd);
     850:	6508                	ld	a0,8(a0)
     852:	f87ff0ef          	jal	7d8 <nulterminate>
    break;
     856:	bfc9                	j	828 <nulterminate+0x50>

0000000000000858 <parsecmd>:
{
     858:	7179                	add	sp,sp,-48
     85a:	f406                	sd	ra,40(sp)
     85c:	f022                	sd	s0,32(sp)
     85e:	ec26                	sd	s1,24(sp)
     860:	e84a                	sd	s2,16(sp)
     862:	1800                	add	s0,sp,48
     864:	fca43c23          	sd	a0,-40(s0)
  es = s + strlen(s);
     868:	84aa                	mv	s1,a0
     86a:	188000ef          	jal	9f2 <strlen>
     86e:	1502                	sll	a0,a0,0x20
     870:	9101                	srl	a0,a0,0x20
     872:	94aa                	add	s1,s1,a0
  cmd = parseline(&s, es);
     874:	85a6                	mv	a1,s1
     876:	fd840513          	add	a0,s0,-40
     87a:	e53ff0ef          	jal	6cc <parseline>
     87e:	892a                	mv	s2,a0
  peek(&s, es, "");
     880:	00001617          	auipc	a2,0x1
     884:	ae060613          	add	a2,a2,-1312 # 1360 <malloc+0x1c8>
     888:	85a6                	mv	a1,s1
     88a:	fd840513          	add	a0,s0,-40
     88e:	bbdff0ef          	jal	44a <peek>
  if(s != es){
     892:	fd843603          	ld	a2,-40(s0)
     896:	00961c63          	bne	a2,s1,8ae <parsecmd+0x56>
  nulterminate(cmd);
     89a:	854a                	mv	a0,s2
     89c:	f3dff0ef          	jal	7d8 <nulterminate>
}
     8a0:	854a                	mv	a0,s2
     8a2:	70a2                	ld	ra,40(sp)
     8a4:	7402                	ld	s0,32(sp)
     8a6:	64e2                	ld	s1,24(sp)
     8a8:	6942                	ld	s2,16(sp)
     8aa:	6145                	add	sp,sp,48
     8ac:	8082                	ret
    fprintf(2, "leftovers: %s\n", s);
     8ae:	00001597          	auipc	a1,0x1
     8b2:	aba58593          	add	a1,a1,-1350 # 1368 <malloc+0x1d0>
     8b6:	4509                	li	a0,2
     8b8:	003000ef          	jal	10ba <fprintf>
    panic("syntax");
     8bc:	00001517          	auipc	a0,0x1
     8c0:	a3c50513          	add	a0,a0,-1476 # 12f8 <malloc+0x160>
     8c4:	f86ff0ef          	jal	4a <panic>

00000000000008c8 <main>:
{
     8c8:	7179                	add	sp,sp,-48
     8ca:	f406                	sd	ra,40(sp)
     8cc:	f022                	sd	s0,32(sp)
     8ce:	ec26                	sd	s1,24(sp)
     8d0:	e84a                	sd	s2,16(sp)
     8d2:	e44e                	sd	s3,8(sp)
     8d4:	e052                	sd	s4,0(sp)
     8d6:	1800                	add	s0,sp,48
  while((fd = open("console", O_RDWR)) >= 0){
     8d8:	00001497          	auipc	s1,0x1
     8dc:	aa048493          	add	s1,s1,-1376 # 1378 <malloc+0x1e0>
     8e0:	4589                	li	a1,2
     8e2:	8526                	mv	a0,s1
     8e4:	40e000ef          	jal	cf2 <open>
     8e8:	00054763          	bltz	a0,8f6 <main+0x2e>
    if(fd >= 3){
     8ec:	4789                	li	a5,2
     8ee:	fea7d9e3          	bge	a5,a0,8e0 <main+0x18>
      close(fd);
     8f2:	3e8000ef          	jal	cda <close>
  while(getcmd(buf, sizeof(buf)) >= 0){
     8f6:	00001497          	auipc	s1,0x1
     8fa:	72a48493          	add	s1,s1,1834 # 2020 <buf.0>
    if(buf[0] == 'c' && buf[1] == 'd' && buf[2] == ' '){
     8fe:	06300913          	li	s2,99
     902:	02000993          	li	s3,32
     906:	a039                	j	914 <main+0x4c>
    if(fork1() == 0)
     908:	f60ff0ef          	jal	68 <fork1>
     90c:	c93d                	beqz	a0,982 <main+0xba>
    wait(0);
     90e:	4501                	li	a0,0
     910:	3aa000ef          	jal	cba <wait>
  while(getcmd(buf, sizeof(buf)) >= 0){
     914:	06400593          	li	a1,100
     918:	8526                	mv	a0,s1
     91a:	ee6ff0ef          	jal	0 <getcmd>
     91e:	06054a63          	bltz	a0,992 <main+0xca>
    if(buf[0] == 'c' && buf[1] == 'd' && buf[2] == ' '){
     922:	0004c783          	lbu	a5,0(s1)
     926:	ff2791e3          	bne	a5,s2,908 <main+0x40>
     92a:	0014c703          	lbu	a4,1(s1)
     92e:	06400793          	li	a5,100
     932:	fcf71be3          	bne	a4,a5,908 <main+0x40>
     936:	0024c783          	lbu	a5,2(s1)
     93a:	fd3797e3          	bne	a5,s3,908 <main+0x40>
      buf[strlen(buf)-1] = 0;  // chop \n
     93e:	00001a17          	auipc	s4,0x1
     942:	6e2a0a13          	add	s4,s4,1762 # 2020 <buf.0>
     946:	8552                	mv	a0,s4
     948:	0aa000ef          	jal	9f2 <strlen>
     94c:	fff5079b          	addw	a5,a0,-1
     950:	1782                	sll	a5,a5,0x20
     952:	9381                	srl	a5,a5,0x20
     954:	9a3e                	add	s4,s4,a5
     956:	000a0023          	sb	zero,0(s4)
      if(chdir(buf+3) < 0)
     95a:	00001517          	auipc	a0,0x1
     95e:	6c950513          	add	a0,a0,1737 # 2023 <buf.0+0x3>
     962:	3c0000ef          	jal	d22 <chdir>
     966:	fa0557e3          	bgez	a0,914 <main+0x4c>
        fprintf(2, "cannot cd %s\n", buf+3);
     96a:	00001617          	auipc	a2,0x1
     96e:	6b960613          	add	a2,a2,1721 # 2023 <buf.0+0x3>
     972:	00001597          	auipc	a1,0x1
     976:	a0e58593          	add	a1,a1,-1522 # 1380 <malloc+0x1e8>
     97a:	4509                	li	a0,2
     97c:	73e000ef          	jal	10ba <fprintf>
     980:	bf51                	j	914 <main+0x4c>
      runcmd(parsecmd(buf));
     982:	00001517          	auipc	a0,0x1
     986:	69e50513          	add	a0,a0,1694 # 2020 <buf.0>
     98a:	ecfff0ef          	jal	858 <parsecmd>
     98e:	f00ff0ef          	jal	8e <runcmd>
  exit(0);
     992:	4501                	li	a0,0
     994:	31e000ef          	jal	cb2 <exit>

0000000000000998 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start()
{
     998:	1141                	add	sp,sp,-16
     99a:	e406                	sd	ra,8(sp)
     99c:	e022                	sd	s0,0(sp)
     99e:	0800                	add	s0,sp,16
  extern int main();
  main();
     9a0:	f29ff0ef          	jal	8c8 <main>
  exit(0);
     9a4:	4501                	li	a0,0
     9a6:	30c000ef          	jal	cb2 <exit>

00000000000009aa <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
     9aa:	1141                	add	sp,sp,-16
     9ac:	e422                	sd	s0,8(sp)
     9ae:	0800                	add	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
     9b0:	87aa                	mv	a5,a0
     9b2:	0585                	add	a1,a1,1
     9b4:	0785                	add	a5,a5,1
     9b6:	fff5c703          	lbu	a4,-1(a1)
     9ba:	fee78fa3          	sb	a4,-1(a5)
     9be:	fb75                	bnez	a4,9b2 <strcpy+0x8>
    ;
  return os;
}
     9c0:	6422                	ld	s0,8(sp)
     9c2:	0141                	add	sp,sp,16
     9c4:	8082                	ret

00000000000009c6 <strcmp>:

int
strcmp(const char *p, const char *q)
{
     9c6:	1141                	add	sp,sp,-16
     9c8:	e422                	sd	s0,8(sp)
     9ca:	0800                	add	s0,sp,16
  while(*p && *p == *q)
     9cc:	00054783          	lbu	a5,0(a0)
     9d0:	cb91                	beqz	a5,9e4 <strcmp+0x1e>
     9d2:	0005c703          	lbu	a4,0(a1)
     9d6:	00f71763          	bne	a4,a5,9e4 <strcmp+0x1e>
    p++, q++;
     9da:	0505                	add	a0,a0,1
     9dc:	0585                	add	a1,a1,1
  while(*p && *p == *q)
     9de:	00054783          	lbu	a5,0(a0)
     9e2:	fbe5                	bnez	a5,9d2 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
     9e4:	0005c503          	lbu	a0,0(a1)
}
     9e8:	40a7853b          	subw	a0,a5,a0
     9ec:	6422                	ld	s0,8(sp)
     9ee:	0141                	add	sp,sp,16
     9f0:	8082                	ret

00000000000009f2 <strlen>:

uint
strlen(const char *s)
{
     9f2:	1141                	add	sp,sp,-16
     9f4:	e422                	sd	s0,8(sp)
     9f6:	0800                	add	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
     9f8:	00054783          	lbu	a5,0(a0)
     9fc:	cf91                	beqz	a5,a18 <strlen+0x26>
     9fe:	0505                	add	a0,a0,1
     a00:	87aa                	mv	a5,a0
     a02:	86be                	mv	a3,a5
     a04:	0785                	add	a5,a5,1
     a06:	fff7c703          	lbu	a4,-1(a5)
     a0a:	ff65                	bnez	a4,a02 <strlen+0x10>
     a0c:	40a6853b          	subw	a0,a3,a0
     a10:	2505                	addw	a0,a0,1
    ;
  return n;
}
     a12:	6422                	ld	s0,8(sp)
     a14:	0141                	add	sp,sp,16
     a16:	8082                	ret
  for(n = 0; s[n]; n++)
     a18:	4501                	li	a0,0
     a1a:	bfe5                	j	a12 <strlen+0x20>

0000000000000a1c <memset>:

void*
memset(void *dst, int c, uint n)
{
     a1c:	1141                	add	sp,sp,-16
     a1e:	e422                	sd	s0,8(sp)
     a20:	0800                	add	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
     a22:	ca19                	beqz	a2,a38 <memset+0x1c>
     a24:	87aa                	mv	a5,a0
     a26:	1602                	sll	a2,a2,0x20
     a28:	9201                	srl	a2,a2,0x20
     a2a:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     a2e:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
     a32:	0785                	add	a5,a5,1
     a34:	fee79de3          	bne	a5,a4,a2e <memset+0x12>
  }
  return dst;
}
     a38:	6422                	ld	s0,8(sp)
     a3a:	0141                	add	sp,sp,16
     a3c:	8082                	ret

0000000000000a3e <strchr>:

char*
strchr(const char *s, char c)
{
     a3e:	1141                	add	sp,sp,-16
     a40:	e422                	sd	s0,8(sp)
     a42:	0800                	add	s0,sp,16
  for(; *s; s++)
     a44:	00054783          	lbu	a5,0(a0)
     a48:	cb99                	beqz	a5,a5e <strchr+0x20>
    if(*s == c)
     a4a:	00f58763          	beq	a1,a5,a58 <strchr+0x1a>
  for(; *s; s++)
     a4e:	0505                	add	a0,a0,1
     a50:	00054783          	lbu	a5,0(a0)
     a54:	fbfd                	bnez	a5,a4a <strchr+0xc>
      return (char*)s;
  return 0;
     a56:	4501                	li	a0,0
}
     a58:	6422                	ld	s0,8(sp)
     a5a:	0141                	add	sp,sp,16
     a5c:	8082                	ret
  return 0;
     a5e:	4501                	li	a0,0
     a60:	bfe5                	j	a58 <strchr+0x1a>

0000000000000a62 <gets>:

char*
gets(char *buf, int max)
{
     a62:	711d                	add	sp,sp,-96
     a64:	ec86                	sd	ra,88(sp)
     a66:	e8a2                	sd	s0,80(sp)
     a68:	e4a6                	sd	s1,72(sp)
     a6a:	e0ca                	sd	s2,64(sp)
     a6c:	fc4e                	sd	s3,56(sp)
     a6e:	f852                	sd	s4,48(sp)
     a70:	f456                	sd	s5,40(sp)
     a72:	f05a                	sd	s6,32(sp)
     a74:	ec5e                	sd	s7,24(sp)
     a76:	1080                	add	s0,sp,96
     a78:	8baa                	mv	s7,a0
     a7a:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
     a7c:	892a                	mv	s2,a0
     a7e:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
     a80:	4aa9                	li	s5,10
     a82:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
     a84:	89a6                	mv	s3,s1
     a86:	2485                	addw	s1,s1,1
     a88:	0344d663          	bge	s1,s4,ab4 <gets+0x52>
    cc = read(0, &c, 1);
     a8c:	4605                	li	a2,1
     a8e:	faf40593          	add	a1,s0,-81
     a92:	4501                	li	a0,0
     a94:	236000ef          	jal	cca <read>
    if(cc < 1)
     a98:	00a05e63          	blez	a0,ab4 <gets+0x52>
    buf[i++] = c;
     a9c:	faf44783          	lbu	a5,-81(s0)
     aa0:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
     aa4:	01578763          	beq	a5,s5,ab2 <gets+0x50>
     aa8:	0905                	add	s2,s2,1
     aaa:	fd679de3          	bne	a5,s6,a84 <gets+0x22>
  for(i=0; i+1 < max; ){
     aae:	89a6                	mv	s3,s1
     ab0:	a011                	j	ab4 <gets+0x52>
     ab2:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
     ab4:	99de                	add	s3,s3,s7
     ab6:	00098023          	sb	zero,0(s3)
  return buf;
}
     aba:	855e                	mv	a0,s7
     abc:	60e6                	ld	ra,88(sp)
     abe:	6446                	ld	s0,80(sp)
     ac0:	64a6                	ld	s1,72(sp)
     ac2:	6906                	ld	s2,64(sp)
     ac4:	79e2                	ld	s3,56(sp)
     ac6:	7a42                	ld	s4,48(sp)
     ac8:	7aa2                	ld	s5,40(sp)
     aca:	7b02                	ld	s6,32(sp)
     acc:	6be2                	ld	s7,24(sp)
     ace:	6125                	add	sp,sp,96
     ad0:	8082                	ret

0000000000000ad2 <stat>:

int
stat(const char *n, struct stat *st)
{
     ad2:	1101                	add	sp,sp,-32
     ad4:	ec06                	sd	ra,24(sp)
     ad6:	e822                	sd	s0,16(sp)
     ad8:	e426                	sd	s1,8(sp)
     ada:	e04a                	sd	s2,0(sp)
     adc:	1000                	add	s0,sp,32
     ade:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     ae0:	4581                	li	a1,0
     ae2:	210000ef          	jal	cf2 <open>
  if(fd < 0)
     ae6:	02054163          	bltz	a0,b08 <stat+0x36>
     aea:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     aec:	85ca                	mv	a1,s2
     aee:	21c000ef          	jal	d0a <fstat>
     af2:	892a                	mv	s2,a0
  close(fd);
     af4:	8526                	mv	a0,s1
     af6:	1e4000ef          	jal	cda <close>
  return r;
}
     afa:	854a                	mv	a0,s2
     afc:	60e2                	ld	ra,24(sp)
     afe:	6442                	ld	s0,16(sp)
     b00:	64a2                	ld	s1,8(sp)
     b02:	6902                	ld	s2,0(sp)
     b04:	6105                	add	sp,sp,32
     b06:	8082                	ret
    return -1;
     b08:	597d                	li	s2,-1
     b0a:	bfc5                	j	afa <stat+0x28>

0000000000000b0c <atoi>:

int
atoi(const char *s)
{
     b0c:	1141                	add	sp,sp,-16
     b0e:	e422                	sd	s0,8(sp)
     b10:	0800                	add	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
     b12:	00054683          	lbu	a3,0(a0)
     b16:	fd06879b          	addw	a5,a3,-48
     b1a:	0ff7f793          	zext.b	a5,a5
     b1e:	4625                	li	a2,9
     b20:	02f66863          	bltu	a2,a5,b50 <atoi+0x44>
     b24:	872a                	mv	a4,a0
  n = 0;
     b26:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
     b28:	0705                	add	a4,a4,1
     b2a:	0025179b          	sllw	a5,a0,0x2
     b2e:	9fa9                	addw	a5,a5,a0
     b30:	0017979b          	sllw	a5,a5,0x1
     b34:	9fb5                	addw	a5,a5,a3
     b36:	fd07851b          	addw	a0,a5,-48
  while('0' <= *s && *s <= '9')
     b3a:	00074683          	lbu	a3,0(a4)
     b3e:	fd06879b          	addw	a5,a3,-48
     b42:	0ff7f793          	zext.b	a5,a5
     b46:	fef671e3          	bgeu	a2,a5,b28 <atoi+0x1c>
  return n;
}
     b4a:	6422                	ld	s0,8(sp)
     b4c:	0141                	add	sp,sp,16
     b4e:	8082                	ret
  n = 0;
     b50:	4501                	li	a0,0
     b52:	bfe5                	j	b4a <atoi+0x3e>

0000000000000b54 <itoa>:

char * itoa(int num) {
     b54:	1141                	add	sp,sp,-16
     b56:	e422                	sd	s0,8(sp)
     b58:	0800                	add	s0,sp,16
	int i = 0;           // index for string when adding digits
	int start, end;      // used to reverse the digits;
	int isneg = (num < 0); // integer (boolean) indicating num is negative
	char tmpchar;        // temp variable used to swap characters

	if (num == 0) { // zero is a special case
     b5a:	cd35                	beqz	a0,bd6 <itoa+0x82>
     b5c:	00001617          	auipc	a2,0x1
     b60:	52c60613          	add	a2,a2,1324 # 2088 <str.0>
     b64:	85b2                	mv	a1,a2
     b66:	872a                	mv	a4,a0
	int i = 0;           // index for string when adding digits
     b68:	4781                	li	a5,0
		str[i] = '\0'; // NULL terminate string
		return str; // return with the string, "0"
	}     // None of the rest executes for zero

	while (num != 0) { // not zero, convert each digit
		str[i++] = (num % 10) + '0'; // add ASCII char in reverse order
     b6a:	4829                	li	a6,10
     b6c:	88be                	mv	a7,a5
     b6e:	2785                	addw	a5,a5,1
     b70:	030766bb          	remw	a3,a4,a6
     b74:	0306869b          	addw	a3,a3,48
     b78:	00d58023          	sb	a3,0(a1)
		num = num / 10; // go to next digit
     b7c:	0307473b          	divw	a4,a4,a6
	while (num != 0) { // not zero, convert each digit
     b80:	0585                	add	a1,a1,1
     b82:	f76d                	bnez	a4,b6c <itoa+0x18>
	}

	if (isneg) str[i++] = '-'; // if negative add the minus sign
     b84:	06054463          	bltz	a0,bec <itoa+0x98>
	str[i] = '\0'; // NULL terminate the string
     b88:	00001717          	auipc	a4,0x1
     b8c:	50070713          	add	a4,a4,1280 # 2088 <str.0>
     b90:	973e                	add	a4,a4,a5
     b92:	00070023          	sb	zero,0(a4)

	// now reverse the string
	start = 0; // initialize start and end to the first and last ASCII
	end = i - 1; // character positions (not the NULL)
     b96:	fff7859b          	addw	a1,a5,-1
	while (start < end) { // swap the char at end with the one at start
     b9a:	02b05763          	blez	a1,bc8 <itoa+0x74>
     b9e:	86ba                	mv	a3,a4
     ba0:	fff7871b          	addw	a4,a5,-1
		tmpchar = str[start];
     ba4:	00064783          	lbu	a5,0(a2)
		str[start] = str[end];
     ba8:	fff6c503          	lbu	a0,-1(a3)
     bac:	00a60023          	sb	a0,0(a2)
		str[end] = tmpchar;
     bb0:	fef68fa3          	sb	a5,-1(a3)
		start++;
		end--;
     bb4:	fff5879b          	addw	a5,a1,-1
     bb8:	0007859b          	sext.w	a1,a5
	while (start < end) { // swap the char at end with the one at start
     bbc:	0605                	add	a2,a2,1
     bbe:	16fd                	add	a3,a3,-1
     bc0:	40f707bb          	subw	a5,a4,a5
     bc4:	feb7c0e3          	blt	a5,a1,ba4 <itoa+0x50>
	}
	return str;
}
     bc8:	00001517          	auipc	a0,0x1
     bcc:	4c050513          	add	a0,a0,1216 # 2088 <str.0>
     bd0:	6422                	ld	s0,8(sp)
     bd2:	0141                	add	sp,sp,16
     bd4:	8082                	ret
		str[i++] = '0'; // set string to "0"
     bd6:	00001797          	auipc	a5,0x1
     bda:	4b278793          	add	a5,a5,1202 # 2088 <str.0>
     bde:	03000713          	li	a4,48
     be2:	00e78023          	sb	a4,0(a5)
		str[i] = '\0'; // NULL terminate string
     be6:	000780a3          	sb	zero,1(a5)
		return str; // return with the string, "0"
     bea:	bff9                	j	bc8 <itoa+0x74>
	if (isneg) str[i++] = '-'; // if negative add the minus sign
     bec:	00001717          	auipc	a4,0x1
     bf0:	49c70713          	add	a4,a4,1180 # 2088 <str.0>
     bf4:	97ba                	add	a5,a5,a4
     bf6:	02d00713          	li	a4,45
     bfa:	00e78023          	sb	a4,0(a5)
     bfe:	0028879b          	addw	a5,a7,2
     c02:	b759                	j	b88 <itoa+0x34>

0000000000000c04 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
     c04:	1141                	add	sp,sp,-16
     c06:	e422                	sd	s0,8(sp)
     c08:	0800                	add	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     c0a:	02b57463          	bgeu	a0,a1,c32 <memmove+0x2e>
    while(n-- > 0)
     c0e:	00c05f63          	blez	a2,c2c <memmove+0x28>
     c12:	1602                	sll	a2,a2,0x20
     c14:	9201                	srl	a2,a2,0x20
     c16:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     c1a:	872a                	mv	a4,a0
      *dst++ = *src++;
     c1c:	0585                	add	a1,a1,1
     c1e:	0705                	add	a4,a4,1
     c20:	fff5c683          	lbu	a3,-1(a1)
     c24:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
     c28:	fee79ae3          	bne	a5,a4,c1c <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     c2c:	6422                	ld	s0,8(sp)
     c2e:	0141                	add	sp,sp,16
     c30:	8082                	ret
    dst += n;
     c32:	00c50733          	add	a4,a0,a2
    src += n;
     c36:	95b2                	add	a1,a1,a2
    while(n-- > 0)
     c38:	fec05ae3          	blez	a2,c2c <memmove+0x28>
     c3c:	fff6079b          	addw	a5,a2,-1
     c40:	1782                	sll	a5,a5,0x20
     c42:	9381                	srl	a5,a5,0x20
     c44:	fff7c793          	not	a5,a5
     c48:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     c4a:	15fd                	add	a1,a1,-1
     c4c:	177d                	add	a4,a4,-1
     c4e:	0005c683          	lbu	a3,0(a1)
     c52:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
     c56:	fee79ae3          	bne	a5,a4,c4a <memmove+0x46>
     c5a:	bfc9                	j	c2c <memmove+0x28>

0000000000000c5c <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     c5c:	1141                	add	sp,sp,-16
     c5e:	e422                	sd	s0,8(sp)
     c60:	0800                	add	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     c62:	ca05                	beqz	a2,c92 <memcmp+0x36>
     c64:	fff6069b          	addw	a3,a2,-1
     c68:	1682                	sll	a3,a3,0x20
     c6a:	9281                	srl	a3,a3,0x20
     c6c:	0685                	add	a3,a3,1
     c6e:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
     c70:	00054783          	lbu	a5,0(a0)
     c74:	0005c703          	lbu	a4,0(a1)
     c78:	00e79863          	bne	a5,a4,c88 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
     c7c:	0505                	add	a0,a0,1
    p2++;
     c7e:	0585                	add	a1,a1,1
  while (n-- > 0) {
     c80:	fed518e3          	bne	a0,a3,c70 <memcmp+0x14>
  }
  return 0;
     c84:	4501                	li	a0,0
     c86:	a019                	j	c8c <memcmp+0x30>
      return *p1 - *p2;
     c88:	40e7853b          	subw	a0,a5,a4
}
     c8c:	6422                	ld	s0,8(sp)
     c8e:	0141                	add	sp,sp,16
     c90:	8082                	ret
  return 0;
     c92:	4501                	li	a0,0
     c94:	bfe5                	j	c8c <memcmp+0x30>

0000000000000c96 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     c96:	1141                	add	sp,sp,-16
     c98:	e406                	sd	ra,8(sp)
     c9a:	e022                	sd	s0,0(sp)
     c9c:	0800                	add	s0,sp,16
  return memmove(dst, src, n);
     c9e:	f67ff0ef          	jal	c04 <memmove>
}
     ca2:	60a2                	ld	ra,8(sp)
     ca4:	6402                	ld	s0,0(sp)
     ca6:	0141                	add	sp,sp,16
     ca8:	8082                	ret

0000000000000caa <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     caa:	4885                	li	a7,1
 ecall
     cac:	00000073          	ecall
 ret
     cb0:	8082                	ret

0000000000000cb2 <exit>:
.global exit
exit:
 li a7, SYS_exit
     cb2:	4889                	li	a7,2
 ecall
     cb4:	00000073          	ecall
 ret
     cb8:	8082                	ret

0000000000000cba <wait>:
.global wait
wait:
 li a7, SYS_wait
     cba:	488d                	li	a7,3
 ecall
     cbc:	00000073          	ecall
 ret
     cc0:	8082                	ret

0000000000000cc2 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     cc2:	4891                	li	a7,4
 ecall
     cc4:	00000073          	ecall
 ret
     cc8:	8082                	ret

0000000000000cca <read>:
.global read
read:
 li a7, SYS_read
     cca:	4895                	li	a7,5
 ecall
     ccc:	00000073          	ecall
 ret
     cd0:	8082                	ret

0000000000000cd2 <write>:
.global write
write:
 li a7, SYS_write
     cd2:	48c1                	li	a7,16
 ecall
     cd4:	00000073          	ecall
 ret
     cd8:	8082                	ret

0000000000000cda <close>:
.global close
close:
 li a7, SYS_close
     cda:	48d5                	li	a7,21
 ecall
     cdc:	00000073          	ecall
 ret
     ce0:	8082                	ret

0000000000000ce2 <kill>:
.global kill
kill:
 li a7, SYS_kill
     ce2:	4899                	li	a7,6
 ecall
     ce4:	00000073          	ecall
 ret
     ce8:	8082                	ret

0000000000000cea <exec>:
.global exec
exec:
 li a7, SYS_exec
     cea:	489d                	li	a7,7
 ecall
     cec:	00000073          	ecall
 ret
     cf0:	8082                	ret

0000000000000cf2 <open>:
.global open
open:
 li a7, SYS_open
     cf2:	48bd                	li	a7,15
 ecall
     cf4:	00000073          	ecall
 ret
     cf8:	8082                	ret

0000000000000cfa <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     cfa:	48c5                	li	a7,17
 ecall
     cfc:	00000073          	ecall
 ret
     d00:	8082                	ret

0000000000000d02 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     d02:	48c9                	li	a7,18
 ecall
     d04:	00000073          	ecall
 ret
     d08:	8082                	ret

0000000000000d0a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     d0a:	48a1                	li	a7,8
 ecall
     d0c:	00000073          	ecall
 ret
     d10:	8082                	ret

0000000000000d12 <link>:
.global link
link:
 li a7, SYS_link
     d12:	48cd                	li	a7,19
 ecall
     d14:	00000073          	ecall
 ret
     d18:	8082                	ret

0000000000000d1a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     d1a:	48d1                	li	a7,20
 ecall
     d1c:	00000073          	ecall
 ret
     d20:	8082                	ret

0000000000000d22 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     d22:	48a5                	li	a7,9
 ecall
     d24:	00000073          	ecall
 ret
     d28:	8082                	ret

0000000000000d2a <dup>:
.global dup
dup:
 li a7, SYS_dup
     d2a:	48a9                	li	a7,10
 ecall
     d2c:	00000073          	ecall
 ret
     d30:	8082                	ret

0000000000000d32 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     d32:	48ad                	li	a7,11
 ecall
     d34:	00000073          	ecall
 ret
     d38:	8082                	ret

0000000000000d3a <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
     d3a:	48b1                	li	a7,12
 ecall
     d3c:	00000073          	ecall
 ret
     d40:	8082                	ret

0000000000000d42 <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
     d42:	48b5                	li	a7,13
 ecall
     d44:	00000073          	ecall
 ret
     d48:	8082                	ret

0000000000000d4a <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     d4a:	48b9                	li	a7,14
 ecall
     d4c:	00000073          	ecall
 ret
     d50:	8082                	ret

0000000000000d52 <nice>:
.global nice
nice:
 li a7, SYS_nice
     d52:	48d9                	li	a7,22
 ecall
     d54:	00000073          	ecall
 ret
     d58:	8082                	ret

0000000000000d5a <getpri>:
.global getpri
getpri:
 li a7, SYS_getpri
     d5a:	48dd                	li	a7,23
 ecall
     d5c:	00000073          	ecall
 ret
     d60:	8082                	ret

0000000000000d62 <setpri>:
.global setpri
setpri:
 li a7, SYS_setpri
     d62:	48e1                	li	a7,24
 ecall
     d64:	00000073          	ecall
 ret
     d68:	8082                	ret

0000000000000d6a <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     d6a:	1101                	add	sp,sp,-32
     d6c:	ec06                	sd	ra,24(sp)
     d6e:	e822                	sd	s0,16(sp)
     d70:	1000                	add	s0,sp,32
     d72:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     d76:	4605                	li	a2,1
     d78:	fef40593          	add	a1,s0,-17
     d7c:	f57ff0ef          	jal	cd2 <write>
}
     d80:	60e2                	ld	ra,24(sp)
     d82:	6442                	ld	s0,16(sp)
     d84:	6105                	add	sp,sp,32
     d86:	8082                	ret

0000000000000d88 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
     d88:	7139                	add	sp,sp,-64
     d8a:	fc06                	sd	ra,56(sp)
     d8c:	f822                	sd	s0,48(sp)
     d8e:	f426                	sd	s1,40(sp)
     d90:	f04a                	sd	s2,32(sp)
     d92:	ec4e                	sd	s3,24(sp)
     d94:	0080                	add	s0,sp,64
     d96:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
     d98:	c299                	beqz	a3,d9e <printint+0x16>
     d9a:	0805c763          	bltz	a1,e28 <printint+0xa0>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
     d9e:	2581                	sext.w	a1,a1
  neg = 0;
     da0:	4881                	li	a7,0
     da2:	fc040693          	add	a3,s0,-64
  }

  i = 0;
     da6:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
     da8:	2601                	sext.w	a2,a2
     daa:	00000517          	auipc	a0,0x0
     dae:	61e50513          	add	a0,a0,1566 # 13c8 <digits>
     db2:	883a                	mv	a6,a4
     db4:	2705                	addw	a4,a4,1
     db6:	02c5f7bb          	remuw	a5,a1,a2
     dba:	1782                	sll	a5,a5,0x20
     dbc:	9381                	srl	a5,a5,0x20
     dbe:	97aa                	add	a5,a5,a0
     dc0:	0007c783          	lbu	a5,0(a5)
     dc4:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
     dc8:	0005879b          	sext.w	a5,a1
     dcc:	02c5d5bb          	divuw	a1,a1,a2
     dd0:	0685                	add	a3,a3,1
     dd2:	fec7f0e3          	bgeu	a5,a2,db2 <printint+0x2a>
  if(neg)
     dd6:	00088c63          	beqz	a7,dee <printint+0x66>
    buf[i++] = '-';
     dda:	fd070793          	add	a5,a4,-48
     dde:	00878733          	add	a4,a5,s0
     de2:	02d00793          	li	a5,45
     de6:	fef70823          	sb	a5,-16(a4)
     dea:	0028071b          	addw	a4,a6,2

  while(--i >= 0)
     dee:	02e05663          	blez	a4,e1a <printint+0x92>
     df2:	fc040793          	add	a5,s0,-64
     df6:	00e78933          	add	s2,a5,a4
     dfa:	fff78993          	add	s3,a5,-1
     dfe:	99ba                	add	s3,s3,a4
     e00:	377d                	addw	a4,a4,-1
     e02:	1702                	sll	a4,a4,0x20
     e04:	9301                	srl	a4,a4,0x20
     e06:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     e0a:	fff94583          	lbu	a1,-1(s2)
     e0e:	8526                	mv	a0,s1
     e10:	f5bff0ef          	jal	d6a <putc>
  while(--i >= 0)
     e14:	197d                	add	s2,s2,-1
     e16:	ff391ae3          	bne	s2,s3,e0a <printint+0x82>
}
     e1a:	70e2                	ld	ra,56(sp)
     e1c:	7442                	ld	s0,48(sp)
     e1e:	74a2                	ld	s1,40(sp)
     e20:	7902                	ld	s2,32(sp)
     e22:	69e2                	ld	s3,24(sp)
     e24:	6121                	add	sp,sp,64
     e26:	8082                	ret
    x = -xx;
     e28:	40b005bb          	negw	a1,a1
    neg = 1;
     e2c:	4885                	li	a7,1
    x = -xx;
     e2e:	bf95                	j	da2 <printint+0x1a>

0000000000000e30 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     e30:	711d                	add	sp,sp,-96
     e32:	ec86                	sd	ra,88(sp)
     e34:	e8a2                	sd	s0,80(sp)
     e36:	e4a6                	sd	s1,72(sp)
     e38:	e0ca                	sd	s2,64(sp)
     e3a:	fc4e                	sd	s3,56(sp)
     e3c:	f852                	sd	s4,48(sp)
     e3e:	f456                	sd	s5,40(sp)
     e40:	f05a                	sd	s6,32(sp)
     e42:	ec5e                	sd	s7,24(sp)
     e44:	e862                	sd	s8,16(sp)
     e46:	e466                	sd	s9,8(sp)
     e48:	e06a                	sd	s10,0(sp)
     e4a:	1080                	add	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
     e4c:	0005c903          	lbu	s2,0(a1)
     e50:	24090763          	beqz	s2,109e <vprintf+0x26e>
     e54:	8b2a                	mv	s6,a0
     e56:	8a2e                	mv	s4,a1
     e58:	8bb2                	mv	s7,a2
  state = 0;
     e5a:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
     e5c:	4481                	li	s1,0
     e5e:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
     e60:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
     e64:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
     e68:	06c00c93          	li	s9,108
     e6c:	a005                	j	e8c <vprintf+0x5c>
        putc(fd, c0);
     e6e:	85ca                	mv	a1,s2
     e70:	855a                	mv	a0,s6
     e72:	ef9ff0ef          	jal	d6a <putc>
     e76:	a019                	j	e7c <vprintf+0x4c>
    } else if(state == '%'){
     e78:	03598263          	beq	s3,s5,e9c <vprintf+0x6c>
  for(i = 0; fmt[i]; i++){
     e7c:	2485                	addw	s1,s1,1
     e7e:	8726                	mv	a4,s1
     e80:	009a07b3          	add	a5,s4,s1
     e84:	0007c903          	lbu	s2,0(a5)
     e88:	20090b63          	beqz	s2,109e <vprintf+0x26e>
    c0 = fmt[i] & 0xff;
     e8c:	0009079b          	sext.w	a5,s2
    if(state == 0){
     e90:	fe0994e3          	bnez	s3,e78 <vprintf+0x48>
      if(c0 == '%'){
     e94:	fd579de3          	bne	a5,s5,e6e <vprintf+0x3e>
        state = '%';
     e98:	89be                	mv	s3,a5
     e9a:	b7cd                	j	e7c <vprintf+0x4c>
      if(c0) c1 = fmt[i+1] & 0xff;
     e9c:	c7c9                	beqz	a5,f26 <vprintf+0xf6>
     e9e:	00ea06b3          	add	a3,s4,a4
     ea2:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
     ea6:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
     ea8:	c681                	beqz	a3,eb0 <vprintf+0x80>
     eaa:	9752                	add	a4,a4,s4
     eac:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
     eb0:	03878f63          	beq	a5,s8,eee <vprintf+0xbe>
      } else if(c0 == 'l' && c1 == 'd'){
     eb4:	05978963          	beq	a5,s9,f06 <vprintf+0xd6>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
     eb8:	07500713          	li	a4,117
     ebc:	0ee78363          	beq	a5,a4,fa2 <vprintf+0x172>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
     ec0:	07800713          	li	a4,120
     ec4:	12e78563          	beq	a5,a4,fee <vprintf+0x1be>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
     ec8:	07000713          	li	a4,112
     ecc:	14e78a63          	beq	a5,a4,1020 <vprintf+0x1f0>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 's'){
     ed0:	07300713          	li	a4,115
     ed4:	18e78863          	beq	a5,a4,1064 <vprintf+0x234>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
     ed8:	02500713          	li	a4,37
     edc:	04e79563          	bne	a5,a4,f26 <vprintf+0xf6>
        putc(fd, '%');
     ee0:	02500593          	li	a1,37
     ee4:	855a                	mv	a0,s6
     ee6:	e85ff0ef          	jal	d6a <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c);
      }
#endif
      state = 0;
     eea:	4981                	li	s3,0
     eec:	bf41                	j	e7c <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 1);
     eee:	008b8913          	add	s2,s7,8
     ef2:	4685                	li	a3,1
     ef4:	4629                	li	a2,10
     ef6:	000ba583          	lw	a1,0(s7)
     efa:	855a                	mv	a0,s6
     efc:	e8dff0ef          	jal	d88 <printint>
     f00:	8bca                	mv	s7,s2
      state = 0;
     f02:	4981                	li	s3,0
     f04:	bfa5                	j	e7c <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'd'){
     f06:	06400793          	li	a5,100
     f0a:	02f68963          	beq	a3,a5,f3c <vprintf+0x10c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     f0e:	06c00793          	li	a5,108
     f12:	04f68263          	beq	a3,a5,f56 <vprintf+0x126>
      } else if(c0 == 'l' && c1 == 'u'){
     f16:	07500793          	li	a5,117
     f1a:	0af68063          	beq	a3,a5,fba <vprintf+0x18a>
      } else if(c0 == 'l' && c1 == 'x'){
     f1e:	07800793          	li	a5,120
     f22:	0ef68263          	beq	a3,a5,1006 <vprintf+0x1d6>
        putc(fd, '%');
     f26:	02500593          	li	a1,37
     f2a:	855a                	mv	a0,s6
     f2c:	e3fff0ef          	jal	d6a <putc>
        putc(fd, c0);
     f30:	85ca                	mv	a1,s2
     f32:	855a                	mv	a0,s6
     f34:	e37ff0ef          	jal	d6a <putc>
      state = 0;
     f38:	4981                	li	s3,0
     f3a:	b789                	j	e7c <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f3c:	008b8913          	add	s2,s7,8
     f40:	4685                	li	a3,1
     f42:	4629                	li	a2,10
     f44:	000ba583          	lw	a1,0(s7)
     f48:	855a                	mv	a0,s6
     f4a:	e3fff0ef          	jal	d88 <printint>
        i += 1;
     f4e:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     f50:	8bca                	mv	s7,s2
      state = 0;
     f52:	4981                	li	s3,0
        i += 1;
     f54:	b725                	j	e7c <vprintf+0x4c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     f56:	06400793          	li	a5,100
     f5a:	02f60763          	beq	a2,a5,f88 <vprintf+0x158>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
     f5e:	07500793          	li	a5,117
     f62:	06f60963          	beq	a2,a5,fd4 <vprintf+0x1a4>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
     f66:	07800793          	li	a5,120
     f6a:	faf61ee3          	bne	a2,a5,f26 <vprintf+0xf6>
        printint(fd, va_arg(ap, uint64), 16, 0);
     f6e:	008b8913          	add	s2,s7,8
     f72:	4681                	li	a3,0
     f74:	4641                	li	a2,16
     f76:	000ba583          	lw	a1,0(s7)
     f7a:	855a                	mv	a0,s6
     f7c:	e0dff0ef          	jal	d88 <printint>
        i += 2;
     f80:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     f82:	8bca                	mv	s7,s2
      state = 0;
     f84:	4981                	li	s3,0
        i += 2;
     f86:	bddd                	j	e7c <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f88:	008b8913          	add	s2,s7,8
     f8c:	4685                	li	a3,1
     f8e:	4629                	li	a2,10
     f90:	000ba583          	lw	a1,0(s7)
     f94:	855a                	mv	a0,s6
     f96:	df3ff0ef          	jal	d88 <printint>
        i += 2;
     f9a:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     f9c:	8bca                	mv	s7,s2
      state = 0;
     f9e:	4981                	li	s3,0
        i += 2;
     fa0:	bdf1                	j	e7c <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 10, 0);
     fa2:	008b8913          	add	s2,s7,8
     fa6:	4681                	li	a3,0
     fa8:	4629                	li	a2,10
     faa:	000ba583          	lw	a1,0(s7)
     fae:	855a                	mv	a0,s6
     fb0:	dd9ff0ef          	jal	d88 <printint>
     fb4:	8bca                	mv	s7,s2
      state = 0;
     fb6:	4981                	li	s3,0
     fb8:	b5d1                	j	e7c <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
     fba:	008b8913          	add	s2,s7,8
     fbe:	4681                	li	a3,0
     fc0:	4629                	li	a2,10
     fc2:	000ba583          	lw	a1,0(s7)
     fc6:	855a                	mv	a0,s6
     fc8:	dc1ff0ef          	jal	d88 <printint>
        i += 1;
     fcc:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     fce:	8bca                	mv	s7,s2
      state = 0;
     fd0:	4981                	li	s3,0
        i += 1;
     fd2:	b56d                	j	e7c <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 10, 0);
     fd4:	008b8913          	add	s2,s7,8
     fd8:	4681                	li	a3,0
     fda:	4629                	li	a2,10
     fdc:	000ba583          	lw	a1,0(s7)
     fe0:	855a                	mv	a0,s6
     fe2:	da7ff0ef          	jal	d88 <printint>
        i += 2;
     fe6:	2489                	addw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     fe8:	8bca                	mv	s7,s2
      state = 0;
     fea:	4981                	li	s3,0
        i += 2;
     fec:	bd41                	j	e7c <vprintf+0x4c>
        printint(fd, va_arg(ap, int), 16, 0);
     fee:	008b8913          	add	s2,s7,8
     ff2:	4681                	li	a3,0
     ff4:	4641                	li	a2,16
     ff6:	000ba583          	lw	a1,0(s7)
     ffa:	855a                	mv	a0,s6
     ffc:	d8dff0ef          	jal	d88 <printint>
    1000:	8bca                	mv	s7,s2
      state = 0;
    1002:	4981                	li	s3,0
    1004:	bda5                	j	e7c <vprintf+0x4c>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1006:	008b8913          	add	s2,s7,8
    100a:	4681                	li	a3,0
    100c:	4641                	li	a2,16
    100e:	000ba583          	lw	a1,0(s7)
    1012:	855a                	mv	a0,s6
    1014:	d75ff0ef          	jal	d88 <printint>
        i += 1;
    1018:	2485                	addw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    101a:	8bca                	mv	s7,s2
      state = 0;
    101c:	4981                	li	s3,0
        i += 1;
    101e:	bdb9                	j	e7c <vprintf+0x4c>
        printptr(fd, va_arg(ap, uint64));
    1020:	008b8d13          	add	s10,s7,8
    1024:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1028:	03000593          	li	a1,48
    102c:	855a                	mv	a0,s6
    102e:	d3dff0ef          	jal	d6a <putc>
  putc(fd, 'x');
    1032:	07800593          	li	a1,120
    1036:	855a                	mv	a0,s6
    1038:	d33ff0ef          	jal	d6a <putc>
    103c:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    103e:	00000b97          	auipc	s7,0x0
    1042:	38ab8b93          	add	s7,s7,906 # 13c8 <digits>
    1046:	03c9d793          	srl	a5,s3,0x3c
    104a:	97de                	add	a5,a5,s7
    104c:	0007c583          	lbu	a1,0(a5)
    1050:	855a                	mv	a0,s6
    1052:	d19ff0ef          	jal	d6a <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1056:	0992                	sll	s3,s3,0x4
    1058:	397d                	addw	s2,s2,-1
    105a:	fe0916e3          	bnez	s2,1046 <vprintf+0x216>
        printptr(fd, va_arg(ap, uint64));
    105e:	8bea                	mv	s7,s10
      state = 0;
    1060:	4981                	li	s3,0
    1062:	bd29                	j	e7c <vprintf+0x4c>
        if((s = va_arg(ap, char*)) == 0)
    1064:	008b8993          	add	s3,s7,8
    1068:	000bb903          	ld	s2,0(s7)
    106c:	00090f63          	beqz	s2,108a <vprintf+0x25a>
        for(; *s; s++)
    1070:	00094583          	lbu	a1,0(s2)
    1074:	c195                	beqz	a1,1098 <vprintf+0x268>
          putc(fd, *s);
    1076:	855a                	mv	a0,s6
    1078:	cf3ff0ef          	jal	d6a <putc>
        for(; *s; s++)
    107c:	0905                	add	s2,s2,1
    107e:	00094583          	lbu	a1,0(s2)
    1082:	f9f5                	bnez	a1,1076 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
    1084:	8bce                	mv	s7,s3
      state = 0;
    1086:	4981                	li	s3,0
    1088:	bbd5                	j	e7c <vprintf+0x4c>
          s = "(null)";
    108a:	00000917          	auipc	s2,0x0
    108e:	33690913          	add	s2,s2,822 # 13c0 <malloc+0x228>
        for(; *s; s++)
    1092:	02800593          	li	a1,40
    1096:	b7c5                	j	1076 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
    1098:	8bce                	mv	s7,s3
      state = 0;
    109a:	4981                	li	s3,0
    109c:	b3c5                	j	e7c <vprintf+0x4c>
    }
  }
}
    109e:	60e6                	ld	ra,88(sp)
    10a0:	6446                	ld	s0,80(sp)
    10a2:	64a6                	ld	s1,72(sp)
    10a4:	6906                	ld	s2,64(sp)
    10a6:	79e2                	ld	s3,56(sp)
    10a8:	7a42                	ld	s4,48(sp)
    10aa:	7aa2                	ld	s5,40(sp)
    10ac:	7b02                	ld	s6,32(sp)
    10ae:	6be2                	ld	s7,24(sp)
    10b0:	6c42                	ld	s8,16(sp)
    10b2:	6ca2                	ld	s9,8(sp)
    10b4:	6d02                	ld	s10,0(sp)
    10b6:	6125                	add	sp,sp,96
    10b8:	8082                	ret

00000000000010ba <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    10ba:	715d                	add	sp,sp,-80
    10bc:	ec06                	sd	ra,24(sp)
    10be:	e822                	sd	s0,16(sp)
    10c0:	1000                	add	s0,sp,32
    10c2:	e010                	sd	a2,0(s0)
    10c4:	e414                	sd	a3,8(s0)
    10c6:	e818                	sd	a4,16(s0)
    10c8:	ec1c                	sd	a5,24(s0)
    10ca:	03043023          	sd	a6,32(s0)
    10ce:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    10d2:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    10d6:	8622                	mv	a2,s0
    10d8:	d59ff0ef          	jal	e30 <vprintf>
}
    10dc:	60e2                	ld	ra,24(sp)
    10de:	6442                	ld	s0,16(sp)
    10e0:	6161                	add	sp,sp,80
    10e2:	8082                	ret

00000000000010e4 <printf>:

void
printf(const char *fmt, ...)
{
    10e4:	711d                	add	sp,sp,-96
    10e6:	ec06                	sd	ra,24(sp)
    10e8:	e822                	sd	s0,16(sp)
    10ea:	1000                	add	s0,sp,32
    10ec:	e40c                	sd	a1,8(s0)
    10ee:	e810                	sd	a2,16(s0)
    10f0:	ec14                	sd	a3,24(s0)
    10f2:	f018                	sd	a4,32(s0)
    10f4:	f41c                	sd	a5,40(s0)
    10f6:	03043823          	sd	a6,48(s0)
    10fa:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    10fe:	00840613          	add	a2,s0,8
    1102:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1106:	85aa                	mv	a1,a0
    1108:	4505                	li	a0,1
    110a:	d27ff0ef          	jal	e30 <vprintf>
}
    110e:	60e2                	ld	ra,24(sp)
    1110:	6442                	ld	s0,16(sp)
    1112:	6125                	add	sp,sp,96
    1114:	8082                	ret

0000000000001116 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1116:	1141                	add	sp,sp,-16
    1118:	e422                	sd	s0,8(sp)
    111a:	0800                	add	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
    111c:	ff050693          	add	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1120:	00001797          	auipc	a5,0x1
    1124:	ef07b783          	ld	a5,-272(a5) # 2010 <freep>
    1128:	a02d                	j	1152 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
    112a:	4618                	lw	a4,8(a2)
    112c:	9f2d                	addw	a4,a4,a1
    112e:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1132:	6398                	ld	a4,0(a5)
    1134:	6310                	ld	a2,0(a4)
    1136:	a83d                	j	1174 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
    1138:	ff852703          	lw	a4,-8(a0)
    113c:	9f31                	addw	a4,a4,a2
    113e:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1140:	ff053683          	ld	a3,-16(a0)
    1144:	a091                	j	1188 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1146:	6398                	ld	a4,0(a5)
    1148:	00e7e463          	bltu	a5,a4,1150 <free+0x3a>
    114c:	00e6ea63          	bltu	a3,a4,1160 <free+0x4a>
{
    1150:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1152:	fed7fae3          	bgeu	a5,a3,1146 <free+0x30>
    1156:	6398                	ld	a4,0(a5)
    1158:	00e6e463          	bltu	a3,a4,1160 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    115c:	fee7eae3          	bltu	a5,a4,1150 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
    1160:	ff852583          	lw	a1,-8(a0)
    1164:	6390                	ld	a2,0(a5)
    1166:	02059813          	sll	a6,a1,0x20
    116a:	01c85713          	srl	a4,a6,0x1c
    116e:	9736                	add	a4,a4,a3
    1170:	fae60de3          	beq	a2,a4,112a <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
    1174:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
    1178:	4790                	lw	a2,8(a5)
    117a:	02061593          	sll	a1,a2,0x20
    117e:	01c5d713          	srl	a4,a1,0x1c
    1182:	973e                	add	a4,a4,a5
    1184:	fae68ae3          	beq	a3,a4,1138 <free+0x22>
    p->s.ptr = bp->s.ptr;
    1188:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    118a:	00001717          	auipc	a4,0x1
    118e:	e8f73323          	sd	a5,-378(a4) # 2010 <freep>
}
    1192:	6422                	ld	s0,8(sp)
    1194:	0141                	add	sp,sp,16
    1196:	8082                	ret

0000000000001198 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
    1198:	7139                	add	sp,sp,-64
    119a:	fc06                	sd	ra,56(sp)
    119c:	f822                	sd	s0,48(sp)
    119e:	f426                	sd	s1,40(sp)
    11a0:	f04a                	sd	s2,32(sp)
    11a2:	ec4e                	sd	s3,24(sp)
    11a4:	e852                	sd	s4,16(sp)
    11a6:	e456                	sd	s5,8(sp)
    11a8:	e05a                	sd	s6,0(sp)
    11aa:	0080                	add	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    11ac:	02051493          	sll	s1,a0,0x20
    11b0:	9081                	srl	s1,s1,0x20
    11b2:	04bd                	add	s1,s1,15
    11b4:	8091                	srl	s1,s1,0x4
    11b6:	0014899b          	addw	s3,s1,1
    11ba:	0485                	add	s1,s1,1
  if((prevp = freep) == 0){
    11bc:	00001517          	auipc	a0,0x1
    11c0:	e5453503          	ld	a0,-428(a0) # 2010 <freep>
    11c4:	c515                	beqz	a0,11f0 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    11c6:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    11c8:	4798                	lw	a4,8(a5)
    11ca:	02977f63          	bgeu	a4,s1,1208 <malloc+0x70>
  if(nu < 4096)
    11ce:	8a4e                	mv	s4,s3
    11d0:	0009871b          	sext.w	a4,s3
    11d4:	6685                	lui	a3,0x1
    11d6:	00d77363          	bgeu	a4,a3,11dc <malloc+0x44>
    11da:	6a05                	lui	s4,0x1
    11dc:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    11e0:	004a1a1b          	sllw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    11e4:	00001917          	auipc	s2,0x1
    11e8:	e2c90913          	add	s2,s2,-468 # 2010 <freep>
  if(p == (char*)-1)
    11ec:	5afd                	li	s5,-1
    11ee:	a885                	j	125e <malloc+0xc6>
    base.s.ptr = freep = prevp = &base;
    11f0:	00001797          	auipc	a5,0x1
    11f4:	eb078793          	add	a5,a5,-336 # 20a0 <base>
    11f8:	00001717          	auipc	a4,0x1
    11fc:	e0f73c23          	sd	a5,-488(a4) # 2010 <freep>
    1200:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1202:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    1206:	b7e1                	j	11ce <malloc+0x36>
      if(p->s.size == nunits)
    1208:	02e48c63          	beq	s1,a4,1240 <malloc+0xa8>
        p->s.size -= nunits;
    120c:	4137073b          	subw	a4,a4,s3
    1210:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1212:	02071693          	sll	a3,a4,0x20
    1216:	01c6d713          	srl	a4,a3,0x1c
    121a:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    121c:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1220:	00001717          	auipc	a4,0x1
    1224:	dea73823          	sd	a0,-528(a4) # 2010 <freep>
      return (void*)(p + 1);
    1228:	01078513          	add	a0,a5,16
      if((p = morecore(nunits)) == 0)
        return 0;
  }
}
    122c:	70e2                	ld	ra,56(sp)
    122e:	7442                	ld	s0,48(sp)
    1230:	74a2                	ld	s1,40(sp)
    1232:	7902                	ld	s2,32(sp)
    1234:	69e2                	ld	s3,24(sp)
    1236:	6a42                	ld	s4,16(sp)
    1238:	6aa2                	ld	s5,8(sp)
    123a:	6b02                	ld	s6,0(sp)
    123c:	6121                	add	sp,sp,64
    123e:	8082                	ret
        prevp->s.ptr = p->s.ptr;
    1240:	6398                	ld	a4,0(a5)
    1242:	e118                	sd	a4,0(a0)
    1244:	bff1                	j	1220 <malloc+0x88>
  hp->s.size = nu;
    1246:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    124a:	0541                	add	a0,a0,16
    124c:	ecbff0ef          	jal	1116 <free>
  return freep;
    1250:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
    1254:	dd61                	beqz	a0,122c <malloc+0x94>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    1256:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1258:	4798                	lw	a4,8(a5)
    125a:	fa9777e3          	bgeu	a4,s1,1208 <malloc+0x70>
    if(p == freep)
    125e:	00093703          	ld	a4,0(s2)
    1262:	853e                	mv	a0,a5
    1264:	fef719e3          	bne	a4,a5,1256 <malloc+0xbe>
  p = sbrk(nu * sizeof(Header));
    1268:	8552                	mv	a0,s4
    126a:	ad1ff0ef          	jal	d3a <sbrk>
  if(p == (char*)-1)
    126e:	fd551ce3          	bne	a0,s5,1246 <malloc+0xae>
        return 0;
    1272:	4501                	li	a0,0
    1274:	bf65                	j	122c <malloc+0x94>
