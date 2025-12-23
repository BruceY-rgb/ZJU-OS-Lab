
uapp.elf:     file format elf64-littleriscv


Disassembly of section .text.init:

0000000000000000 <_start>:
   0:	0c00006f          	j	c0 <main>

Disassembly of section .text.getpid:

0000000000000004 <getpid>:
   4:	fe010113          	addi	sp,sp,-32
   8:	00813c23          	sd	s0,24(sp)
   c:	02010413          	addi	s0,sp,32
  10:	fe843783          	ld	a5,-24(s0)
  14:	0ac00893          	li	a7,172
  18:	00000073          	ecall
  1c:	00050793          	mv	a5,a0
  20:	fef43423          	sd	a5,-24(s0)
  24:	fe843783          	ld	a5,-24(s0)
  28:	00078513          	mv	a0,a5
  2c:	01813403          	ld	s0,24(sp)
  30:	02010113          	addi	sp,sp,32
  34:	00008067          	ret

Disassembly of section .text.fork:

0000000000000038 <fork>:
  38:	fe010113          	addi	sp,sp,-32
  3c:	00813c23          	sd	s0,24(sp)
  40:	02010413          	addi	s0,sp,32
  44:	fe843783          	ld	a5,-24(s0)
  48:	0dc00893          	li	a7,220
  4c:	00000073          	ecall
  50:	00050793          	mv	a5,a0
  54:	fef43423          	sd	a5,-24(s0)
  58:	fe843783          	ld	a5,-24(s0)
  5c:	00078513          	mv	a0,a5
  60:	01813403          	ld	s0,24(sp)
  64:	02010113          	addi	sp,sp,32
  68:	00008067          	ret

Disassembly of section .text.wait:

000000000000006c <wait>:
  6c:	fd010113          	addi	sp,sp,-48
  70:	02813423          	sd	s0,40(sp)
  74:	03010413          	addi	s0,sp,48
  78:	00050793          	mv	a5,a0
  7c:	fcf42e23          	sw	a5,-36(s0)
  80:	fe042623          	sw	zero,-20(s0)
  84:	0100006f          	j	94 <wait+0x28>
  88:	fec42783          	lw	a5,-20(s0)
  8c:	0017879b          	addiw	a5,a5,1
  90:	fef42623          	sw	a5,-20(s0)
  94:	fec42783          	lw	a5,-20(s0)
  98:	00078713          	mv	a4,a5
  9c:	fdc42783          	lw	a5,-36(s0)
  a0:	0007071b          	sext.w	a4,a4
  a4:	0007879b          	sext.w	a5,a5
  a8:	fef760e3          	bltu	a4,a5,88 <wait+0x1c>
  ac:	00000013          	nop
  b0:	00000013          	nop
  b4:	02813403          	ld	s0,40(sp)
  b8:	03010113          	addi	sp,sp,48
  bc:	00008067          	ret

Disassembly of section .text.main:

00000000000000c0 <main>:
  c0:	fe010113          	addi	sp,sp,-32
  c4:	00113c23          	sd	ra,24(sp)
  c8:	00813823          	sd	s0,16(sp)
  cc:	02010413          	addi	s0,sp,32
  d0:	fe042623          	sw	zero,-20(s0)
  d4:	0500006f          	j	124 <main+0x64>
  d8:	00000097          	auipc	ra,0x0
  dc:	f2c080e7          	jalr	-212(ra) # 4 <getpid>
  e0:	00050593          	mv	a1,a0
  e4:	00001797          	auipc	a5,0x1
  e8:	56878793          	addi	a5,a5,1384 # 164c <global_variable>
  ec:	0007a783          	lw	a5,0(a5)
  f0:	0017871b          	addiw	a4,a5,1
  f4:	0007069b          	sext.w	a3,a4
  f8:	00001717          	auipc	a4,0x1
  fc:	55470713          	addi	a4,a4,1364 # 164c <global_variable>
 100:	00d72023          	sw	a3,0(a4)
 104:	00078613          	mv	a2,a5
 108:	00001517          	auipc	a0,0x1
 10c:	3f050513          	addi	a0,a0,1008 # 14f8 <printf+0x2c0>
 110:	00001097          	auipc	ra,0x1
 114:	128080e7          	jalr	296(ra) # 1238 <printf>
 118:	fec42783          	lw	a5,-20(s0)
 11c:	0017879b          	addiw	a5,a5,1
 120:	fef42623          	sw	a5,-20(s0)
 124:	fec42783          	lw	a5,-20(s0)
 128:	0007871b          	sext.w	a4,a5
 12c:	00200793          	li	a5,2
 130:	fae7d4e3          	bge	a5,a4,d8 <main+0x18>
 134:	00001717          	auipc	a4,0x1
 138:	51c70713          	addi	a4,a4,1308 # 1650 <placeholder>
 13c:	000017b7          	lui	a5,0x1
 140:	00f707b3          	add	a5,a4,a5
 144:	05a00713          	li	a4,90
 148:	00e78023          	sb	a4,0(a5) # 1000 <vprintfmt+0x5c8>
 14c:	00001717          	auipc	a4,0x1
 150:	50470713          	addi	a4,a4,1284 # 1650 <placeholder>
 154:	000017b7          	lui	a5,0x1
 158:	00f707b3          	add	a5,a4,a5
 15c:	04a00713          	li	a4,74
 160:	00e780a3          	sb	a4,1(a5) # 1001 <vprintfmt+0x5c9>
 164:	00001717          	auipc	a4,0x1
 168:	4ec70713          	addi	a4,a4,1260 # 1650 <placeholder>
 16c:	000017b7          	lui	a5,0x1
 170:	00f707b3          	add	a5,a4,a5
 174:	05500713          	li	a4,85
 178:	00e78123          	sb	a4,2(a5) # 1002 <vprintfmt+0x5ca>
 17c:	00001717          	auipc	a4,0x1
 180:	4d470713          	addi	a4,a4,1236 # 1650 <placeholder>
 184:	000017b7          	lui	a5,0x1
 188:	00f707b3          	add	a5,a4,a5
 18c:	02000713          	li	a4,32
 190:	00e781a3          	sb	a4,3(a5) # 1003 <vprintfmt+0x5cb>
 194:	00001717          	auipc	a4,0x1
 198:	4bc70713          	addi	a4,a4,1212 # 1650 <placeholder>
 19c:	000017b7          	lui	a5,0x1
 1a0:	00f707b3          	add	a5,a4,a5
 1a4:	04f00713          	li	a4,79
 1a8:	00e78223          	sb	a4,4(a5) # 1004 <vprintfmt+0x5cc>
 1ac:	00001717          	auipc	a4,0x1
 1b0:	4a470713          	addi	a4,a4,1188 # 1650 <placeholder>
 1b4:	000017b7          	lui	a5,0x1
 1b8:	00f707b3          	add	a5,a4,a5
 1bc:	05300713          	li	a4,83
 1c0:	00e782a3          	sb	a4,5(a5) # 1005 <vprintfmt+0x5cd>
 1c4:	00001717          	auipc	a4,0x1
 1c8:	48c70713          	addi	a4,a4,1164 # 1650 <placeholder>
 1cc:	000017b7          	lui	a5,0x1
 1d0:	00f707b3          	add	a5,a4,a5
 1d4:	02000713          	li	a4,32
 1d8:	00e78323          	sb	a4,6(a5) # 1006 <vprintfmt+0x5ce>
 1dc:	00001717          	auipc	a4,0x1
 1e0:	47470713          	addi	a4,a4,1140 # 1650 <placeholder>
 1e4:	000017b7          	lui	a5,0x1
 1e8:	00f707b3          	add	a5,a4,a5
 1ec:	04c00713          	li	a4,76
 1f0:	00e783a3          	sb	a4,7(a5) # 1007 <vprintfmt+0x5cf>
 1f4:	00001717          	auipc	a4,0x1
 1f8:	45c70713          	addi	a4,a4,1116 # 1650 <placeholder>
 1fc:	000017b7          	lui	a5,0x1
 200:	00f707b3          	add	a5,a4,a5
 204:	06100713          	li	a4,97
 208:	00e78423          	sb	a4,8(a5) # 1008 <vprintfmt+0x5d0>
 20c:	00001717          	auipc	a4,0x1
 210:	44470713          	addi	a4,a4,1092 # 1650 <placeholder>
 214:	000017b7          	lui	a5,0x1
 218:	00f707b3          	add	a5,a4,a5
 21c:	06200713          	li	a4,98
 220:	00e784a3          	sb	a4,9(a5) # 1009 <vprintfmt+0x5d1>
 224:	00001717          	auipc	a4,0x1
 228:	42c70713          	addi	a4,a4,1068 # 1650 <placeholder>
 22c:	000017b7          	lui	a5,0x1
 230:	00f707b3          	add	a5,a4,a5
 234:	03500713          	li	a4,53
 238:	00e78523          	sb	a4,10(a5) # 100a <vprintfmt+0x5d2>
 23c:	00001717          	auipc	a4,0x1
 240:	41470713          	addi	a4,a4,1044 # 1650 <placeholder>
 244:	000017b7          	lui	a5,0x1
 248:	00f707b3          	add	a5,a4,a5
 24c:	000785a3          	sb	zero,11(a5) # 100b <vprintfmt+0x5d3>
 250:	00000097          	auipc	ra,0x0
 254:	de8080e7          	jalr	-536(ra) # 38 <fork>
 258:	00050793          	mv	a5,a0
 25c:	fef42423          	sw	a5,-24(s0)
 260:	fe842783          	lw	a5,-24(s0)
 264:	0007879b          	sext.w	a5,a5
 268:	08079263          	bnez	a5,2ec <main+0x22c>
 26c:	00000097          	auipc	ra,0x0
 270:	d98080e7          	jalr	-616(ra) # 4 <getpid>
 274:	00050793          	mv	a5,a0
 278:	00002617          	auipc	a2,0x2
 27c:	3d860613          	addi	a2,a2,984 # 2650 <placeholder+0x1000>
 280:	00078593          	mv	a1,a5
 284:	00001517          	auipc	a0,0x1
 288:	2ac50513          	addi	a0,a0,684 # 1530 <printf+0x2f8>
 28c:	00001097          	auipc	ra,0x1
 290:	fac080e7          	jalr	-84(ra) # 1238 <printf>
 294:	00000097          	auipc	ra,0x0
 298:	d70080e7          	jalr	-656(ra) # 4 <getpid>
 29c:	00050593          	mv	a1,a0
 2a0:	00001797          	auipc	a5,0x1
 2a4:	3ac78793          	addi	a5,a5,940 # 164c <global_variable>
 2a8:	0007a783          	lw	a5,0(a5)
 2ac:	0017871b          	addiw	a4,a5,1
 2b0:	0007069b          	sext.w	a3,a4
 2b4:	00001717          	auipc	a4,0x1
 2b8:	39870713          	addi	a4,a4,920 # 164c <global_variable>
 2bc:	00d72023          	sw	a3,0(a4)
 2c0:	00078613          	mv	a2,a5
 2c4:	00001517          	auipc	a0,0x1
 2c8:	29c50513          	addi	a0,a0,668 # 1560 <printf+0x328>
 2cc:	00001097          	auipc	ra,0x1
 2d0:	f6c080e7          	jalr	-148(ra) # 1238 <printf>
 2d4:	500007b7          	lui	a5,0x50000
 2d8:	fff78513          	addi	a0,a5,-1 # 4fffffff <buffer+0x4fffc9a7>
 2dc:	00000097          	auipc	ra,0x0
 2e0:	d90080e7          	jalr	-624(ra) # 6c <wait>
 2e4:	00000013          	nop
 2e8:	fadff06f          	j	294 <main+0x1d4>
 2ec:	00000097          	auipc	ra,0x0
 2f0:	d18080e7          	jalr	-744(ra) # 4 <getpid>
 2f4:	00050793          	mv	a5,a0
 2f8:	00002617          	auipc	a2,0x2
 2fc:	35860613          	addi	a2,a2,856 # 2650 <placeholder+0x1000>
 300:	00078593          	mv	a1,a5
 304:	00001517          	auipc	a0,0x1
 308:	29450513          	addi	a0,a0,660 # 1598 <printf+0x360>
 30c:	00001097          	auipc	ra,0x1
 310:	f2c080e7          	jalr	-212(ra) # 1238 <printf>
 314:	00000097          	auipc	ra,0x0
 318:	cf0080e7          	jalr	-784(ra) # 4 <getpid>
 31c:	00050593          	mv	a1,a0
 320:	00001797          	auipc	a5,0x1
 324:	32c78793          	addi	a5,a5,812 # 164c <global_variable>
 328:	0007a783          	lw	a5,0(a5)
 32c:	0017871b          	addiw	a4,a5,1
 330:	0007069b          	sext.w	a3,a4
 334:	00001717          	auipc	a4,0x1
 338:	31870713          	addi	a4,a4,792 # 164c <global_variable>
 33c:	00d72023          	sw	a3,0(a4)
 340:	00078613          	mv	a2,a5
 344:	00001517          	auipc	a0,0x1
 348:	28450513          	addi	a0,a0,644 # 15c8 <printf+0x390>
 34c:	00001097          	auipc	ra,0x1
 350:	eec080e7          	jalr	-276(ra) # 1238 <printf>
 354:	500007b7          	lui	a5,0x50000
 358:	fff78513          	addi	a0,a5,-1 # 4fffffff <buffer+0x4fffc9a7>
 35c:	00000097          	auipc	ra,0x0
 360:	d10080e7          	jalr	-752(ra) # 6c <wait>
 364:	00000013          	nop
 368:	fadff06f          	j	314 <main+0x254>

Disassembly of section .text.putc:

000000000000036c <putc>:
 36c:	fe010113          	addi	sp,sp,-32
 370:	00813c23          	sd	s0,24(sp)
 374:	02010413          	addi	s0,sp,32
 378:	00050793          	mv	a5,a0
 37c:	fef42623          	sw	a5,-20(s0)
 380:	00003797          	auipc	a5,0x3
 384:	2d078793          	addi	a5,a5,720 # 3650 <tail>
 388:	0007a783          	lw	a5,0(a5)
 38c:	0017871b          	addiw	a4,a5,1
 390:	0007069b          	sext.w	a3,a4
 394:	00003717          	auipc	a4,0x3
 398:	2bc70713          	addi	a4,a4,700 # 3650 <tail>
 39c:	00d72023          	sw	a3,0(a4)
 3a0:	fec42703          	lw	a4,-20(s0)
 3a4:	0ff77713          	zext.b	a4,a4
 3a8:	00003697          	auipc	a3,0x3
 3ac:	2b068693          	addi	a3,a3,688 # 3658 <buffer>
 3b0:	00f687b3          	add	a5,a3,a5
 3b4:	00e78023          	sb	a4,0(a5)
 3b8:	fec42783          	lw	a5,-20(s0)
 3bc:	0ff7f793          	zext.b	a5,a5
 3c0:	0007879b          	sext.w	a5,a5
 3c4:	00078513          	mv	a0,a5
 3c8:	01813403          	ld	s0,24(sp)
 3cc:	02010113          	addi	sp,sp,32
 3d0:	00008067          	ret

Disassembly of section .text.isspace:

00000000000003d4 <isspace>:
 3d4:	fe010113          	addi	sp,sp,-32
 3d8:	00813c23          	sd	s0,24(sp)
 3dc:	02010413          	addi	s0,sp,32
 3e0:	00050793          	mv	a5,a0
 3e4:	fef42623          	sw	a5,-20(s0)
 3e8:	fec42783          	lw	a5,-20(s0)
 3ec:	0007871b          	sext.w	a4,a5
 3f0:	02000793          	li	a5,32
 3f4:	02f70263          	beq	a4,a5,418 <isspace+0x44>
 3f8:	fec42783          	lw	a5,-20(s0)
 3fc:	0007871b          	sext.w	a4,a5
 400:	00800793          	li	a5,8
 404:	00e7de63          	bge	a5,a4,420 <isspace+0x4c>
 408:	fec42783          	lw	a5,-20(s0)
 40c:	0007871b          	sext.w	a4,a5
 410:	00d00793          	li	a5,13
 414:	00e7c663          	blt	a5,a4,420 <isspace+0x4c>
 418:	00100793          	li	a5,1
 41c:	0080006f          	j	424 <isspace+0x50>
 420:	00000793          	li	a5,0
 424:	00078513          	mv	a0,a5
 428:	01813403          	ld	s0,24(sp)
 42c:	02010113          	addi	sp,sp,32
 430:	00008067          	ret

Disassembly of section .text.strtol:

0000000000000434 <strtol>:
 434:	fb010113          	addi	sp,sp,-80
 438:	04113423          	sd	ra,72(sp)
 43c:	04813023          	sd	s0,64(sp)
 440:	05010413          	addi	s0,sp,80
 444:	fca43423          	sd	a0,-56(s0)
 448:	fcb43023          	sd	a1,-64(s0)
 44c:	00060793          	mv	a5,a2
 450:	faf42e23          	sw	a5,-68(s0)
 454:	fe043423          	sd	zero,-24(s0)
 458:	fe0403a3          	sb	zero,-25(s0)
 45c:	fc843783          	ld	a5,-56(s0)
 460:	fcf43c23          	sd	a5,-40(s0)
 464:	0100006f          	j	474 <strtol+0x40>
 468:	fd843783          	ld	a5,-40(s0)
 46c:	00178793          	addi	a5,a5,1
 470:	fcf43c23          	sd	a5,-40(s0)
 474:	fd843783          	ld	a5,-40(s0)
 478:	0007c783          	lbu	a5,0(a5)
 47c:	0007879b          	sext.w	a5,a5
 480:	00078513          	mv	a0,a5
 484:	00000097          	auipc	ra,0x0
 488:	f50080e7          	jalr	-176(ra) # 3d4 <isspace>
 48c:	00050793          	mv	a5,a0
 490:	fc079ce3          	bnez	a5,468 <strtol+0x34>
 494:	fd843783          	ld	a5,-40(s0)
 498:	0007c783          	lbu	a5,0(a5)
 49c:	00078713          	mv	a4,a5
 4a0:	02d00793          	li	a5,45
 4a4:	00f71e63          	bne	a4,a5,4c0 <strtol+0x8c>
 4a8:	00100793          	li	a5,1
 4ac:	fef403a3          	sb	a5,-25(s0)
 4b0:	fd843783          	ld	a5,-40(s0)
 4b4:	00178793          	addi	a5,a5,1
 4b8:	fcf43c23          	sd	a5,-40(s0)
 4bc:	0240006f          	j	4e0 <strtol+0xac>
 4c0:	fd843783          	ld	a5,-40(s0)
 4c4:	0007c783          	lbu	a5,0(a5)
 4c8:	00078713          	mv	a4,a5
 4cc:	02b00793          	li	a5,43
 4d0:	00f71863          	bne	a4,a5,4e0 <strtol+0xac>
 4d4:	fd843783          	ld	a5,-40(s0)
 4d8:	00178793          	addi	a5,a5,1
 4dc:	fcf43c23          	sd	a5,-40(s0)
 4e0:	fbc42783          	lw	a5,-68(s0)
 4e4:	0007879b          	sext.w	a5,a5
 4e8:	06079c63          	bnez	a5,560 <strtol+0x12c>
 4ec:	fd843783          	ld	a5,-40(s0)
 4f0:	0007c783          	lbu	a5,0(a5)
 4f4:	00078713          	mv	a4,a5
 4f8:	03000793          	li	a5,48
 4fc:	04f71e63          	bne	a4,a5,558 <strtol+0x124>
 500:	fd843783          	ld	a5,-40(s0)
 504:	00178793          	addi	a5,a5,1
 508:	fcf43c23          	sd	a5,-40(s0)
 50c:	fd843783          	ld	a5,-40(s0)
 510:	0007c783          	lbu	a5,0(a5)
 514:	00078713          	mv	a4,a5
 518:	07800793          	li	a5,120
 51c:	00f70c63          	beq	a4,a5,534 <strtol+0x100>
 520:	fd843783          	ld	a5,-40(s0)
 524:	0007c783          	lbu	a5,0(a5)
 528:	00078713          	mv	a4,a5
 52c:	05800793          	li	a5,88
 530:	00f71e63          	bne	a4,a5,54c <strtol+0x118>
 534:	01000793          	li	a5,16
 538:	faf42e23          	sw	a5,-68(s0)
 53c:	fd843783          	ld	a5,-40(s0)
 540:	00178793          	addi	a5,a5,1
 544:	fcf43c23          	sd	a5,-40(s0)
 548:	0180006f          	j	560 <strtol+0x12c>
 54c:	00800793          	li	a5,8
 550:	faf42e23          	sw	a5,-68(s0)
 554:	00c0006f          	j	560 <strtol+0x12c>
 558:	00a00793          	li	a5,10
 55c:	faf42e23          	sw	a5,-68(s0)
 560:	fd843783          	ld	a5,-40(s0)
 564:	0007c783          	lbu	a5,0(a5)
 568:	00078713          	mv	a4,a5
 56c:	02f00793          	li	a5,47
 570:	02e7f863          	bgeu	a5,a4,5a0 <strtol+0x16c>
 574:	fd843783          	ld	a5,-40(s0)
 578:	0007c783          	lbu	a5,0(a5)
 57c:	00078713          	mv	a4,a5
 580:	03900793          	li	a5,57
 584:	00e7ee63          	bltu	a5,a4,5a0 <strtol+0x16c>
 588:	fd843783          	ld	a5,-40(s0)
 58c:	0007c783          	lbu	a5,0(a5)
 590:	0007879b          	sext.w	a5,a5
 594:	fd07879b          	addiw	a5,a5,-48
 598:	fcf42a23          	sw	a5,-44(s0)
 59c:	0800006f          	j	61c <strtol+0x1e8>
 5a0:	fd843783          	ld	a5,-40(s0)
 5a4:	0007c783          	lbu	a5,0(a5)
 5a8:	00078713          	mv	a4,a5
 5ac:	06000793          	li	a5,96
 5b0:	02e7f863          	bgeu	a5,a4,5e0 <strtol+0x1ac>
 5b4:	fd843783          	ld	a5,-40(s0)
 5b8:	0007c783          	lbu	a5,0(a5)
 5bc:	00078713          	mv	a4,a5
 5c0:	07a00793          	li	a5,122
 5c4:	00e7ee63          	bltu	a5,a4,5e0 <strtol+0x1ac>
 5c8:	fd843783          	ld	a5,-40(s0)
 5cc:	0007c783          	lbu	a5,0(a5)
 5d0:	0007879b          	sext.w	a5,a5
 5d4:	fa97879b          	addiw	a5,a5,-87
 5d8:	fcf42a23          	sw	a5,-44(s0)
 5dc:	0400006f          	j	61c <strtol+0x1e8>
 5e0:	fd843783          	ld	a5,-40(s0)
 5e4:	0007c783          	lbu	a5,0(a5)
 5e8:	00078713          	mv	a4,a5
 5ec:	04000793          	li	a5,64
 5f0:	06e7f863          	bgeu	a5,a4,660 <strtol+0x22c>
 5f4:	fd843783          	ld	a5,-40(s0)
 5f8:	0007c783          	lbu	a5,0(a5)
 5fc:	00078713          	mv	a4,a5
 600:	05a00793          	li	a5,90
 604:	04e7ee63          	bltu	a5,a4,660 <strtol+0x22c>
 608:	fd843783          	ld	a5,-40(s0)
 60c:	0007c783          	lbu	a5,0(a5)
 610:	0007879b          	sext.w	a5,a5
 614:	fc97879b          	addiw	a5,a5,-55
 618:	fcf42a23          	sw	a5,-44(s0)
 61c:	fd442783          	lw	a5,-44(s0)
 620:	00078713          	mv	a4,a5
 624:	fbc42783          	lw	a5,-68(s0)
 628:	0007071b          	sext.w	a4,a4
 62c:	0007879b          	sext.w	a5,a5
 630:	02f75663          	bge	a4,a5,65c <strtol+0x228>
 634:	fbc42703          	lw	a4,-68(s0)
 638:	fe843783          	ld	a5,-24(s0)
 63c:	02f70733          	mul	a4,a4,a5
 640:	fd442783          	lw	a5,-44(s0)
 644:	00f707b3          	add	a5,a4,a5
 648:	fef43423          	sd	a5,-24(s0)
 64c:	fd843783          	ld	a5,-40(s0)
 650:	00178793          	addi	a5,a5,1
 654:	fcf43c23          	sd	a5,-40(s0)
 658:	f09ff06f          	j	560 <strtol+0x12c>
 65c:	00000013          	nop
 660:	fc043783          	ld	a5,-64(s0)
 664:	00078863          	beqz	a5,674 <strtol+0x240>
 668:	fc043783          	ld	a5,-64(s0)
 66c:	fd843703          	ld	a4,-40(s0)
 670:	00e7b023          	sd	a4,0(a5)
 674:	fe744783          	lbu	a5,-25(s0)
 678:	0ff7f793          	zext.b	a5,a5
 67c:	00078863          	beqz	a5,68c <strtol+0x258>
 680:	fe843783          	ld	a5,-24(s0)
 684:	40f007b3          	neg	a5,a5
 688:	0080006f          	j	690 <strtol+0x25c>
 68c:	fe843783          	ld	a5,-24(s0)
 690:	00078513          	mv	a0,a5
 694:	04813083          	ld	ra,72(sp)
 698:	04013403          	ld	s0,64(sp)
 69c:	05010113          	addi	sp,sp,80
 6a0:	00008067          	ret

Disassembly of section .text.puts_wo_nl:

00000000000006a4 <puts_wo_nl>:
 6a4:	fd010113          	addi	sp,sp,-48
 6a8:	02113423          	sd	ra,40(sp)
 6ac:	02813023          	sd	s0,32(sp)
 6b0:	03010413          	addi	s0,sp,48
 6b4:	fca43c23          	sd	a0,-40(s0)
 6b8:	fcb43823          	sd	a1,-48(s0)
 6bc:	fd043783          	ld	a5,-48(s0)
 6c0:	00079863          	bnez	a5,6d0 <puts_wo_nl+0x2c>
 6c4:	00001797          	auipc	a5,0x1
 6c8:	f3c78793          	addi	a5,a5,-196 # 1600 <printf+0x3c8>
 6cc:	fcf43823          	sd	a5,-48(s0)
 6d0:	fd043783          	ld	a5,-48(s0)
 6d4:	fef43423          	sd	a5,-24(s0)
 6d8:	0240006f          	j	6fc <puts_wo_nl+0x58>
 6dc:	fe843783          	ld	a5,-24(s0)
 6e0:	00178713          	addi	a4,a5,1
 6e4:	fee43423          	sd	a4,-24(s0)
 6e8:	0007c783          	lbu	a5,0(a5)
 6ec:	0007871b          	sext.w	a4,a5
 6f0:	fd843783          	ld	a5,-40(s0)
 6f4:	00070513          	mv	a0,a4
 6f8:	000780e7          	jalr	a5
 6fc:	fe843783          	ld	a5,-24(s0)
 700:	0007c783          	lbu	a5,0(a5)
 704:	fc079ce3          	bnez	a5,6dc <puts_wo_nl+0x38>
 708:	fe843703          	ld	a4,-24(s0)
 70c:	fd043783          	ld	a5,-48(s0)
 710:	40f707b3          	sub	a5,a4,a5
 714:	0007879b          	sext.w	a5,a5
 718:	00078513          	mv	a0,a5
 71c:	02813083          	ld	ra,40(sp)
 720:	02013403          	ld	s0,32(sp)
 724:	03010113          	addi	sp,sp,48
 728:	00008067          	ret

Disassembly of section .text.print_dec_int:

000000000000072c <print_dec_int>:
 72c:	f9010113          	addi	sp,sp,-112
 730:	06113423          	sd	ra,104(sp)
 734:	06813023          	sd	s0,96(sp)
 738:	07010413          	addi	s0,sp,112
 73c:	faa43423          	sd	a0,-88(s0)
 740:	fab43023          	sd	a1,-96(s0)
 744:	00060793          	mv	a5,a2
 748:	f8d43823          	sd	a3,-112(s0)
 74c:	f8f40fa3          	sb	a5,-97(s0)
 750:	f9f44783          	lbu	a5,-97(s0)
 754:	0ff7f793          	zext.b	a5,a5
 758:	02078863          	beqz	a5,788 <print_dec_int+0x5c>
 75c:	fa043703          	ld	a4,-96(s0)
 760:	fff00793          	li	a5,-1
 764:	03f79793          	slli	a5,a5,0x3f
 768:	02f71063          	bne	a4,a5,788 <print_dec_int+0x5c>
 76c:	00001597          	auipc	a1,0x1
 770:	e9c58593          	addi	a1,a1,-356 # 1608 <printf+0x3d0>
 774:	fa843503          	ld	a0,-88(s0)
 778:	00000097          	auipc	ra,0x0
 77c:	f2c080e7          	jalr	-212(ra) # 6a4 <puts_wo_nl>
 780:	00050793          	mv	a5,a0
 784:	2a00006f          	j	a24 <print_dec_int+0x2f8>
 788:	f9043783          	ld	a5,-112(s0)
 78c:	00c7a783          	lw	a5,12(a5)
 790:	00079a63          	bnez	a5,7a4 <print_dec_int+0x78>
 794:	fa043783          	ld	a5,-96(s0)
 798:	00079663          	bnez	a5,7a4 <print_dec_int+0x78>
 79c:	00000793          	li	a5,0
 7a0:	2840006f          	j	a24 <print_dec_int+0x2f8>
 7a4:	fe0407a3          	sb	zero,-17(s0)
 7a8:	f9f44783          	lbu	a5,-97(s0)
 7ac:	0ff7f793          	zext.b	a5,a5
 7b0:	02078063          	beqz	a5,7d0 <print_dec_int+0xa4>
 7b4:	fa043783          	ld	a5,-96(s0)
 7b8:	0007dc63          	bgez	a5,7d0 <print_dec_int+0xa4>
 7bc:	00100793          	li	a5,1
 7c0:	fef407a3          	sb	a5,-17(s0)
 7c4:	fa043783          	ld	a5,-96(s0)
 7c8:	40f007b3          	neg	a5,a5
 7cc:	faf43023          	sd	a5,-96(s0)
 7d0:	fe042423          	sw	zero,-24(s0)
 7d4:	f9f44783          	lbu	a5,-97(s0)
 7d8:	0ff7f793          	zext.b	a5,a5
 7dc:	02078863          	beqz	a5,80c <print_dec_int+0xe0>
 7e0:	fef44783          	lbu	a5,-17(s0)
 7e4:	0ff7f793          	zext.b	a5,a5
 7e8:	00079e63          	bnez	a5,804 <print_dec_int+0xd8>
 7ec:	f9043783          	ld	a5,-112(s0)
 7f0:	0057c783          	lbu	a5,5(a5)
 7f4:	00079863          	bnez	a5,804 <print_dec_int+0xd8>
 7f8:	f9043783          	ld	a5,-112(s0)
 7fc:	0047c783          	lbu	a5,4(a5)
 800:	00078663          	beqz	a5,80c <print_dec_int+0xe0>
 804:	00100793          	li	a5,1
 808:	0080006f          	j	810 <print_dec_int+0xe4>
 80c:	00000793          	li	a5,0
 810:	fcf40ba3          	sb	a5,-41(s0)
 814:	fd744783          	lbu	a5,-41(s0)
 818:	0017f793          	andi	a5,a5,1
 81c:	fcf40ba3          	sb	a5,-41(s0)
 820:	fa043703          	ld	a4,-96(s0)
 824:	00a00793          	li	a5,10
 828:	02f777b3          	remu	a5,a4,a5
 82c:	0ff7f713          	zext.b	a4,a5
 830:	fe842783          	lw	a5,-24(s0)
 834:	0017869b          	addiw	a3,a5,1
 838:	fed42423          	sw	a3,-24(s0)
 83c:	0307071b          	addiw	a4,a4,48
 840:	0ff77713          	zext.b	a4,a4
 844:	ff078793          	addi	a5,a5,-16
 848:	008787b3          	add	a5,a5,s0
 84c:	fce78423          	sb	a4,-56(a5)
 850:	fa043703          	ld	a4,-96(s0)
 854:	00a00793          	li	a5,10
 858:	02f757b3          	divu	a5,a4,a5
 85c:	faf43023          	sd	a5,-96(s0)
 860:	fa043783          	ld	a5,-96(s0)
 864:	fa079ee3          	bnez	a5,820 <print_dec_int+0xf4>
 868:	f9043783          	ld	a5,-112(s0)
 86c:	00c7a783          	lw	a5,12(a5)
 870:	00078713          	mv	a4,a5
 874:	fff00793          	li	a5,-1
 878:	02f71063          	bne	a4,a5,898 <print_dec_int+0x16c>
 87c:	f9043783          	ld	a5,-112(s0)
 880:	0037c783          	lbu	a5,3(a5)
 884:	00078a63          	beqz	a5,898 <print_dec_int+0x16c>
 888:	f9043783          	ld	a5,-112(s0)
 88c:	0087a703          	lw	a4,8(a5)
 890:	f9043783          	ld	a5,-112(s0)
 894:	00e7a623          	sw	a4,12(a5)
 898:	fe042223          	sw	zero,-28(s0)
 89c:	f9043783          	ld	a5,-112(s0)
 8a0:	0087a703          	lw	a4,8(a5)
 8a4:	fe842783          	lw	a5,-24(s0)
 8a8:	fcf42823          	sw	a5,-48(s0)
 8ac:	f9043783          	ld	a5,-112(s0)
 8b0:	00c7a783          	lw	a5,12(a5)
 8b4:	fcf42623          	sw	a5,-52(s0)
 8b8:	fd042783          	lw	a5,-48(s0)
 8bc:	00078593          	mv	a1,a5
 8c0:	fcc42783          	lw	a5,-52(s0)
 8c4:	00078613          	mv	a2,a5
 8c8:	0006069b          	sext.w	a3,a2
 8cc:	0005879b          	sext.w	a5,a1
 8d0:	00f6d463          	bge	a3,a5,8d8 <print_dec_int+0x1ac>
 8d4:	00058613          	mv	a2,a1
 8d8:	0006079b          	sext.w	a5,a2
 8dc:	40f707bb          	subw	a5,a4,a5
 8e0:	0007871b          	sext.w	a4,a5
 8e4:	fd744783          	lbu	a5,-41(s0)
 8e8:	0007879b          	sext.w	a5,a5
 8ec:	40f707bb          	subw	a5,a4,a5
 8f0:	fef42023          	sw	a5,-32(s0)
 8f4:	0280006f          	j	91c <print_dec_int+0x1f0>
 8f8:	fa843783          	ld	a5,-88(s0)
 8fc:	02000513          	li	a0,32
 900:	000780e7          	jalr	a5
 904:	fe442783          	lw	a5,-28(s0)
 908:	0017879b          	addiw	a5,a5,1
 90c:	fef42223          	sw	a5,-28(s0)
 910:	fe042783          	lw	a5,-32(s0)
 914:	fff7879b          	addiw	a5,a5,-1
 918:	fef42023          	sw	a5,-32(s0)
 91c:	fe042783          	lw	a5,-32(s0)
 920:	0007879b          	sext.w	a5,a5
 924:	fcf04ae3          	bgtz	a5,8f8 <print_dec_int+0x1cc>
 928:	fd744783          	lbu	a5,-41(s0)
 92c:	0ff7f793          	zext.b	a5,a5
 930:	04078463          	beqz	a5,978 <print_dec_int+0x24c>
 934:	fef44783          	lbu	a5,-17(s0)
 938:	0ff7f793          	zext.b	a5,a5
 93c:	00078663          	beqz	a5,948 <print_dec_int+0x21c>
 940:	02d00793          	li	a5,45
 944:	01c0006f          	j	960 <print_dec_int+0x234>
 948:	f9043783          	ld	a5,-112(s0)
 94c:	0057c783          	lbu	a5,5(a5)
 950:	00078663          	beqz	a5,95c <print_dec_int+0x230>
 954:	02b00793          	li	a5,43
 958:	0080006f          	j	960 <print_dec_int+0x234>
 95c:	02000793          	li	a5,32
 960:	fa843703          	ld	a4,-88(s0)
 964:	00078513          	mv	a0,a5
 968:	000700e7          	jalr	a4
 96c:	fe442783          	lw	a5,-28(s0)
 970:	0017879b          	addiw	a5,a5,1
 974:	fef42223          	sw	a5,-28(s0)
 978:	fe842783          	lw	a5,-24(s0)
 97c:	fcf42e23          	sw	a5,-36(s0)
 980:	0280006f          	j	9a8 <print_dec_int+0x27c>
 984:	fa843783          	ld	a5,-88(s0)
 988:	03000513          	li	a0,48
 98c:	000780e7          	jalr	a5
 990:	fe442783          	lw	a5,-28(s0)
 994:	0017879b          	addiw	a5,a5,1
 998:	fef42223          	sw	a5,-28(s0)
 99c:	fdc42783          	lw	a5,-36(s0)
 9a0:	0017879b          	addiw	a5,a5,1
 9a4:	fcf42e23          	sw	a5,-36(s0)
 9a8:	f9043783          	ld	a5,-112(s0)
 9ac:	00c7a703          	lw	a4,12(a5)
 9b0:	fd744783          	lbu	a5,-41(s0)
 9b4:	0007879b          	sext.w	a5,a5
 9b8:	40f707bb          	subw	a5,a4,a5
 9bc:	0007871b          	sext.w	a4,a5
 9c0:	fdc42783          	lw	a5,-36(s0)
 9c4:	0007879b          	sext.w	a5,a5
 9c8:	fae7cee3          	blt	a5,a4,984 <print_dec_int+0x258>
 9cc:	fe842783          	lw	a5,-24(s0)
 9d0:	fff7879b          	addiw	a5,a5,-1
 9d4:	fcf42c23          	sw	a5,-40(s0)
 9d8:	03c0006f          	j	a14 <print_dec_int+0x2e8>
 9dc:	fd842783          	lw	a5,-40(s0)
 9e0:	ff078793          	addi	a5,a5,-16
 9e4:	008787b3          	add	a5,a5,s0
 9e8:	fc87c783          	lbu	a5,-56(a5)
 9ec:	0007871b          	sext.w	a4,a5
 9f0:	fa843783          	ld	a5,-88(s0)
 9f4:	00070513          	mv	a0,a4
 9f8:	000780e7          	jalr	a5
 9fc:	fe442783          	lw	a5,-28(s0)
 a00:	0017879b          	addiw	a5,a5,1
 a04:	fef42223          	sw	a5,-28(s0)
 a08:	fd842783          	lw	a5,-40(s0)
 a0c:	fff7879b          	addiw	a5,a5,-1
 a10:	fcf42c23          	sw	a5,-40(s0)
 a14:	fd842783          	lw	a5,-40(s0)
 a18:	0007879b          	sext.w	a5,a5
 a1c:	fc07d0e3          	bgez	a5,9dc <print_dec_int+0x2b0>
 a20:	fe442783          	lw	a5,-28(s0)
 a24:	00078513          	mv	a0,a5
 a28:	06813083          	ld	ra,104(sp)
 a2c:	06013403          	ld	s0,96(sp)
 a30:	07010113          	addi	sp,sp,112
 a34:	00008067          	ret

Disassembly of section .text.vprintfmt:

0000000000000a38 <vprintfmt>:
     a38:	f4010113          	addi	sp,sp,-192
     a3c:	0a113c23          	sd	ra,184(sp)
     a40:	0a813823          	sd	s0,176(sp)
     a44:	0c010413          	addi	s0,sp,192
     a48:	f4a43c23          	sd	a0,-168(s0)
     a4c:	f4b43823          	sd	a1,-176(s0)
     a50:	f4c43423          	sd	a2,-184(s0)
     a54:	f8043023          	sd	zero,-128(s0)
     a58:	f8043423          	sd	zero,-120(s0)
     a5c:	fe042623          	sw	zero,-20(s0)
     a60:	7b40006f          	j	1214 <vprintfmt+0x7dc>
     a64:	f8044783          	lbu	a5,-128(s0)
     a68:	74078663          	beqz	a5,11b4 <vprintfmt+0x77c>
     a6c:	f5043783          	ld	a5,-176(s0)
     a70:	0007c783          	lbu	a5,0(a5)
     a74:	00078713          	mv	a4,a5
     a78:	02300793          	li	a5,35
     a7c:	00f71863          	bne	a4,a5,a8c <vprintfmt+0x54>
     a80:	00100793          	li	a5,1
     a84:	f8f40123          	sb	a5,-126(s0)
     a88:	7800006f          	j	1208 <vprintfmt+0x7d0>
     a8c:	f5043783          	ld	a5,-176(s0)
     a90:	0007c783          	lbu	a5,0(a5)
     a94:	00078713          	mv	a4,a5
     a98:	03000793          	li	a5,48
     a9c:	00f71863          	bne	a4,a5,aac <vprintfmt+0x74>
     aa0:	00100793          	li	a5,1
     aa4:	f8f401a3          	sb	a5,-125(s0)
     aa8:	7600006f          	j	1208 <vprintfmt+0x7d0>
     aac:	f5043783          	ld	a5,-176(s0)
     ab0:	0007c783          	lbu	a5,0(a5)
     ab4:	00078713          	mv	a4,a5
     ab8:	06c00793          	li	a5,108
     abc:	04f70063          	beq	a4,a5,afc <vprintfmt+0xc4>
     ac0:	f5043783          	ld	a5,-176(s0)
     ac4:	0007c783          	lbu	a5,0(a5)
     ac8:	00078713          	mv	a4,a5
     acc:	07a00793          	li	a5,122
     ad0:	02f70663          	beq	a4,a5,afc <vprintfmt+0xc4>
     ad4:	f5043783          	ld	a5,-176(s0)
     ad8:	0007c783          	lbu	a5,0(a5)
     adc:	00078713          	mv	a4,a5
     ae0:	07400793          	li	a5,116
     ae4:	00f70c63          	beq	a4,a5,afc <vprintfmt+0xc4>
     ae8:	f5043783          	ld	a5,-176(s0)
     aec:	0007c783          	lbu	a5,0(a5)
     af0:	00078713          	mv	a4,a5
     af4:	06a00793          	li	a5,106
     af8:	00f71863          	bne	a4,a5,b08 <vprintfmt+0xd0>
     afc:	00100793          	li	a5,1
     b00:	f8f400a3          	sb	a5,-127(s0)
     b04:	7040006f          	j	1208 <vprintfmt+0x7d0>
     b08:	f5043783          	ld	a5,-176(s0)
     b0c:	0007c783          	lbu	a5,0(a5)
     b10:	00078713          	mv	a4,a5
     b14:	02b00793          	li	a5,43
     b18:	00f71863          	bne	a4,a5,b28 <vprintfmt+0xf0>
     b1c:	00100793          	li	a5,1
     b20:	f8f402a3          	sb	a5,-123(s0)
     b24:	6e40006f          	j	1208 <vprintfmt+0x7d0>
     b28:	f5043783          	ld	a5,-176(s0)
     b2c:	0007c783          	lbu	a5,0(a5)
     b30:	00078713          	mv	a4,a5
     b34:	02000793          	li	a5,32
     b38:	00f71863          	bne	a4,a5,b48 <vprintfmt+0x110>
     b3c:	00100793          	li	a5,1
     b40:	f8f40223          	sb	a5,-124(s0)
     b44:	6c40006f          	j	1208 <vprintfmt+0x7d0>
     b48:	f5043783          	ld	a5,-176(s0)
     b4c:	0007c783          	lbu	a5,0(a5)
     b50:	00078713          	mv	a4,a5
     b54:	02a00793          	li	a5,42
     b58:	00f71e63          	bne	a4,a5,b74 <vprintfmt+0x13c>
     b5c:	f4843783          	ld	a5,-184(s0)
     b60:	00878713          	addi	a4,a5,8
     b64:	f4e43423          	sd	a4,-184(s0)
     b68:	0007a783          	lw	a5,0(a5)
     b6c:	f8f42423          	sw	a5,-120(s0)
     b70:	6980006f          	j	1208 <vprintfmt+0x7d0>
     b74:	f5043783          	ld	a5,-176(s0)
     b78:	0007c783          	lbu	a5,0(a5)
     b7c:	00078713          	mv	a4,a5
     b80:	03000793          	li	a5,48
     b84:	04e7f863          	bgeu	a5,a4,bd4 <vprintfmt+0x19c>
     b88:	f5043783          	ld	a5,-176(s0)
     b8c:	0007c783          	lbu	a5,0(a5)
     b90:	00078713          	mv	a4,a5
     b94:	03900793          	li	a5,57
     b98:	02e7ee63          	bltu	a5,a4,bd4 <vprintfmt+0x19c>
     b9c:	f5043783          	ld	a5,-176(s0)
     ba0:	f5040713          	addi	a4,s0,-176
     ba4:	00a00613          	li	a2,10
     ba8:	00070593          	mv	a1,a4
     bac:	00078513          	mv	a0,a5
     bb0:	00000097          	auipc	ra,0x0
     bb4:	884080e7          	jalr	-1916(ra) # 434 <strtol>
     bb8:	00050793          	mv	a5,a0
     bbc:	0007879b          	sext.w	a5,a5
     bc0:	f8f42423          	sw	a5,-120(s0)
     bc4:	f5043783          	ld	a5,-176(s0)
     bc8:	fff78793          	addi	a5,a5,-1
     bcc:	f4f43823          	sd	a5,-176(s0)
     bd0:	6380006f          	j	1208 <vprintfmt+0x7d0>
     bd4:	f5043783          	ld	a5,-176(s0)
     bd8:	0007c783          	lbu	a5,0(a5)
     bdc:	00078713          	mv	a4,a5
     be0:	02e00793          	li	a5,46
     be4:	06f71a63          	bne	a4,a5,c58 <vprintfmt+0x220>
     be8:	f5043783          	ld	a5,-176(s0)
     bec:	00178793          	addi	a5,a5,1
     bf0:	f4f43823          	sd	a5,-176(s0)
     bf4:	f5043783          	ld	a5,-176(s0)
     bf8:	0007c783          	lbu	a5,0(a5)
     bfc:	00078713          	mv	a4,a5
     c00:	02a00793          	li	a5,42
     c04:	00f71e63          	bne	a4,a5,c20 <vprintfmt+0x1e8>
     c08:	f4843783          	ld	a5,-184(s0)
     c0c:	00878713          	addi	a4,a5,8
     c10:	f4e43423          	sd	a4,-184(s0)
     c14:	0007a783          	lw	a5,0(a5)
     c18:	f8f42623          	sw	a5,-116(s0)
     c1c:	5ec0006f          	j	1208 <vprintfmt+0x7d0>
     c20:	f5043783          	ld	a5,-176(s0)
     c24:	f5040713          	addi	a4,s0,-176
     c28:	00a00613          	li	a2,10
     c2c:	00070593          	mv	a1,a4
     c30:	00078513          	mv	a0,a5
     c34:	00000097          	auipc	ra,0x0
     c38:	800080e7          	jalr	-2048(ra) # 434 <strtol>
     c3c:	00050793          	mv	a5,a0
     c40:	0007879b          	sext.w	a5,a5
     c44:	f8f42623          	sw	a5,-116(s0)
     c48:	f5043783          	ld	a5,-176(s0)
     c4c:	fff78793          	addi	a5,a5,-1
     c50:	f4f43823          	sd	a5,-176(s0)
     c54:	5b40006f          	j	1208 <vprintfmt+0x7d0>
     c58:	f5043783          	ld	a5,-176(s0)
     c5c:	0007c783          	lbu	a5,0(a5)
     c60:	00078713          	mv	a4,a5
     c64:	07800793          	li	a5,120
     c68:	02f70663          	beq	a4,a5,c94 <vprintfmt+0x25c>
     c6c:	f5043783          	ld	a5,-176(s0)
     c70:	0007c783          	lbu	a5,0(a5)
     c74:	00078713          	mv	a4,a5
     c78:	05800793          	li	a5,88
     c7c:	00f70c63          	beq	a4,a5,c94 <vprintfmt+0x25c>
     c80:	f5043783          	ld	a5,-176(s0)
     c84:	0007c783          	lbu	a5,0(a5)
     c88:	00078713          	mv	a4,a5
     c8c:	07000793          	li	a5,112
     c90:	30f71263          	bne	a4,a5,f94 <vprintfmt+0x55c>
     c94:	f5043783          	ld	a5,-176(s0)
     c98:	0007c783          	lbu	a5,0(a5)
     c9c:	00078713          	mv	a4,a5
     ca0:	07000793          	li	a5,112
     ca4:	00f70663          	beq	a4,a5,cb0 <vprintfmt+0x278>
     ca8:	f8144783          	lbu	a5,-127(s0)
     cac:	00078663          	beqz	a5,cb8 <vprintfmt+0x280>
     cb0:	00100793          	li	a5,1
     cb4:	0080006f          	j	cbc <vprintfmt+0x284>
     cb8:	00000793          	li	a5,0
     cbc:	faf403a3          	sb	a5,-89(s0)
     cc0:	fa744783          	lbu	a5,-89(s0)
     cc4:	0017f793          	andi	a5,a5,1
     cc8:	faf403a3          	sb	a5,-89(s0)
     ccc:	fa744783          	lbu	a5,-89(s0)
     cd0:	0ff7f793          	zext.b	a5,a5
     cd4:	00078c63          	beqz	a5,cec <vprintfmt+0x2b4>
     cd8:	f4843783          	ld	a5,-184(s0)
     cdc:	00878713          	addi	a4,a5,8
     ce0:	f4e43423          	sd	a4,-184(s0)
     ce4:	0007b783          	ld	a5,0(a5)
     ce8:	01c0006f          	j	d04 <vprintfmt+0x2cc>
     cec:	f4843783          	ld	a5,-184(s0)
     cf0:	00878713          	addi	a4,a5,8
     cf4:	f4e43423          	sd	a4,-184(s0)
     cf8:	0007a783          	lw	a5,0(a5)
     cfc:	02079793          	slli	a5,a5,0x20
     d00:	0207d793          	srli	a5,a5,0x20
     d04:	fef43023          	sd	a5,-32(s0)
     d08:	f8c42783          	lw	a5,-116(s0)
     d0c:	02079463          	bnez	a5,d34 <vprintfmt+0x2fc>
     d10:	fe043783          	ld	a5,-32(s0)
     d14:	02079063          	bnez	a5,d34 <vprintfmt+0x2fc>
     d18:	f5043783          	ld	a5,-176(s0)
     d1c:	0007c783          	lbu	a5,0(a5)
     d20:	00078713          	mv	a4,a5
     d24:	07000793          	li	a5,112
     d28:	00f70663          	beq	a4,a5,d34 <vprintfmt+0x2fc>
     d2c:	f8040023          	sb	zero,-128(s0)
     d30:	4d80006f          	j	1208 <vprintfmt+0x7d0>
     d34:	f5043783          	ld	a5,-176(s0)
     d38:	0007c783          	lbu	a5,0(a5)
     d3c:	00078713          	mv	a4,a5
     d40:	07000793          	li	a5,112
     d44:	00f70a63          	beq	a4,a5,d58 <vprintfmt+0x320>
     d48:	f8244783          	lbu	a5,-126(s0)
     d4c:	00078a63          	beqz	a5,d60 <vprintfmt+0x328>
     d50:	fe043783          	ld	a5,-32(s0)
     d54:	00078663          	beqz	a5,d60 <vprintfmt+0x328>
     d58:	00100793          	li	a5,1
     d5c:	0080006f          	j	d64 <vprintfmt+0x32c>
     d60:	00000793          	li	a5,0
     d64:	faf40323          	sb	a5,-90(s0)
     d68:	fa644783          	lbu	a5,-90(s0)
     d6c:	0017f793          	andi	a5,a5,1
     d70:	faf40323          	sb	a5,-90(s0)
     d74:	fc042e23          	sw	zero,-36(s0)
     d78:	f5043783          	ld	a5,-176(s0)
     d7c:	0007c783          	lbu	a5,0(a5)
     d80:	00078713          	mv	a4,a5
     d84:	05800793          	li	a5,88
     d88:	00f71863          	bne	a4,a5,d98 <vprintfmt+0x360>
     d8c:	00001797          	auipc	a5,0x1
     d90:	89478793          	addi	a5,a5,-1900 # 1620 <upperxdigits.1>
     d94:	00c0006f          	j	da0 <vprintfmt+0x368>
     d98:	00001797          	auipc	a5,0x1
     d9c:	8a078793          	addi	a5,a5,-1888 # 1638 <lowerxdigits.0>
     da0:	f8f43c23          	sd	a5,-104(s0)
     da4:	fe043783          	ld	a5,-32(s0)
     da8:	00f7f793          	andi	a5,a5,15
     dac:	f9843703          	ld	a4,-104(s0)
     db0:	00f70733          	add	a4,a4,a5
     db4:	fdc42783          	lw	a5,-36(s0)
     db8:	0017869b          	addiw	a3,a5,1
     dbc:	fcd42e23          	sw	a3,-36(s0)
     dc0:	00074703          	lbu	a4,0(a4)
     dc4:	ff078793          	addi	a5,a5,-16
     dc8:	008787b3          	add	a5,a5,s0
     dcc:	f8e78023          	sb	a4,-128(a5)
     dd0:	fe043783          	ld	a5,-32(s0)
     dd4:	0047d793          	srli	a5,a5,0x4
     dd8:	fef43023          	sd	a5,-32(s0)
     ddc:	fe043783          	ld	a5,-32(s0)
     de0:	fc0792e3          	bnez	a5,da4 <vprintfmt+0x36c>
     de4:	f8c42783          	lw	a5,-116(s0)
     de8:	00078713          	mv	a4,a5
     dec:	fff00793          	li	a5,-1
     df0:	02f71663          	bne	a4,a5,e1c <vprintfmt+0x3e4>
     df4:	f8344783          	lbu	a5,-125(s0)
     df8:	02078263          	beqz	a5,e1c <vprintfmt+0x3e4>
     dfc:	f8842703          	lw	a4,-120(s0)
     e00:	fa644783          	lbu	a5,-90(s0)
     e04:	0007879b          	sext.w	a5,a5
     e08:	0017979b          	slliw	a5,a5,0x1
     e0c:	0007879b          	sext.w	a5,a5
     e10:	40f707bb          	subw	a5,a4,a5
     e14:	0007879b          	sext.w	a5,a5
     e18:	f8f42623          	sw	a5,-116(s0)
     e1c:	f8842703          	lw	a4,-120(s0)
     e20:	fa644783          	lbu	a5,-90(s0)
     e24:	0007879b          	sext.w	a5,a5
     e28:	0017979b          	slliw	a5,a5,0x1
     e2c:	0007879b          	sext.w	a5,a5
     e30:	40f707bb          	subw	a5,a4,a5
     e34:	0007871b          	sext.w	a4,a5
     e38:	fdc42783          	lw	a5,-36(s0)
     e3c:	f8f42a23          	sw	a5,-108(s0)
     e40:	f8c42783          	lw	a5,-116(s0)
     e44:	f8f42823          	sw	a5,-112(s0)
     e48:	f9442783          	lw	a5,-108(s0)
     e4c:	00078593          	mv	a1,a5
     e50:	f9042783          	lw	a5,-112(s0)
     e54:	00078613          	mv	a2,a5
     e58:	0006069b          	sext.w	a3,a2
     e5c:	0005879b          	sext.w	a5,a1
     e60:	00f6d463          	bge	a3,a5,e68 <vprintfmt+0x430>
     e64:	00058613          	mv	a2,a1
     e68:	0006079b          	sext.w	a5,a2
     e6c:	40f707bb          	subw	a5,a4,a5
     e70:	fcf42c23          	sw	a5,-40(s0)
     e74:	0280006f          	j	e9c <vprintfmt+0x464>
     e78:	f5843783          	ld	a5,-168(s0)
     e7c:	02000513          	li	a0,32
     e80:	000780e7          	jalr	a5
     e84:	fec42783          	lw	a5,-20(s0)
     e88:	0017879b          	addiw	a5,a5,1
     e8c:	fef42623          	sw	a5,-20(s0)
     e90:	fd842783          	lw	a5,-40(s0)
     e94:	fff7879b          	addiw	a5,a5,-1
     e98:	fcf42c23          	sw	a5,-40(s0)
     e9c:	fd842783          	lw	a5,-40(s0)
     ea0:	0007879b          	sext.w	a5,a5
     ea4:	fcf04ae3          	bgtz	a5,e78 <vprintfmt+0x440>
     ea8:	fa644783          	lbu	a5,-90(s0)
     eac:	0ff7f793          	zext.b	a5,a5
     eb0:	04078463          	beqz	a5,ef8 <vprintfmt+0x4c0>
     eb4:	f5843783          	ld	a5,-168(s0)
     eb8:	03000513          	li	a0,48
     ebc:	000780e7          	jalr	a5
     ec0:	f5043783          	ld	a5,-176(s0)
     ec4:	0007c783          	lbu	a5,0(a5)
     ec8:	00078713          	mv	a4,a5
     ecc:	05800793          	li	a5,88
     ed0:	00f71663          	bne	a4,a5,edc <vprintfmt+0x4a4>
     ed4:	05800793          	li	a5,88
     ed8:	0080006f          	j	ee0 <vprintfmt+0x4a8>
     edc:	07800793          	li	a5,120
     ee0:	f5843703          	ld	a4,-168(s0)
     ee4:	00078513          	mv	a0,a5
     ee8:	000700e7          	jalr	a4
     eec:	fec42783          	lw	a5,-20(s0)
     ef0:	0027879b          	addiw	a5,a5,2
     ef4:	fef42623          	sw	a5,-20(s0)
     ef8:	fdc42783          	lw	a5,-36(s0)
     efc:	fcf42a23          	sw	a5,-44(s0)
     f00:	0280006f          	j	f28 <vprintfmt+0x4f0>
     f04:	f5843783          	ld	a5,-168(s0)
     f08:	03000513          	li	a0,48
     f0c:	000780e7          	jalr	a5
     f10:	fec42783          	lw	a5,-20(s0)
     f14:	0017879b          	addiw	a5,a5,1
     f18:	fef42623          	sw	a5,-20(s0)
     f1c:	fd442783          	lw	a5,-44(s0)
     f20:	0017879b          	addiw	a5,a5,1
     f24:	fcf42a23          	sw	a5,-44(s0)
     f28:	f8c42703          	lw	a4,-116(s0)
     f2c:	fd442783          	lw	a5,-44(s0)
     f30:	0007879b          	sext.w	a5,a5
     f34:	fce7c8e3          	blt	a5,a4,f04 <vprintfmt+0x4cc>
     f38:	fdc42783          	lw	a5,-36(s0)
     f3c:	fff7879b          	addiw	a5,a5,-1
     f40:	fcf42823          	sw	a5,-48(s0)
     f44:	03c0006f          	j	f80 <vprintfmt+0x548>
     f48:	fd042783          	lw	a5,-48(s0)
     f4c:	ff078793          	addi	a5,a5,-16
     f50:	008787b3          	add	a5,a5,s0
     f54:	f807c783          	lbu	a5,-128(a5)
     f58:	0007871b          	sext.w	a4,a5
     f5c:	f5843783          	ld	a5,-168(s0)
     f60:	00070513          	mv	a0,a4
     f64:	000780e7          	jalr	a5
     f68:	fec42783          	lw	a5,-20(s0)
     f6c:	0017879b          	addiw	a5,a5,1
     f70:	fef42623          	sw	a5,-20(s0)
     f74:	fd042783          	lw	a5,-48(s0)
     f78:	fff7879b          	addiw	a5,a5,-1
     f7c:	fcf42823          	sw	a5,-48(s0)
     f80:	fd042783          	lw	a5,-48(s0)
     f84:	0007879b          	sext.w	a5,a5
     f88:	fc07d0e3          	bgez	a5,f48 <vprintfmt+0x510>
     f8c:	f8040023          	sb	zero,-128(s0)
     f90:	2780006f          	j	1208 <vprintfmt+0x7d0>
     f94:	f5043783          	ld	a5,-176(s0)
     f98:	0007c783          	lbu	a5,0(a5)
     f9c:	00078713          	mv	a4,a5
     fa0:	06400793          	li	a5,100
     fa4:	02f70663          	beq	a4,a5,fd0 <vprintfmt+0x598>
     fa8:	f5043783          	ld	a5,-176(s0)
     fac:	0007c783          	lbu	a5,0(a5)
     fb0:	00078713          	mv	a4,a5
     fb4:	06900793          	li	a5,105
     fb8:	00f70c63          	beq	a4,a5,fd0 <vprintfmt+0x598>
     fbc:	f5043783          	ld	a5,-176(s0)
     fc0:	0007c783          	lbu	a5,0(a5)
     fc4:	00078713          	mv	a4,a5
     fc8:	07500793          	li	a5,117
     fcc:	08f71263          	bne	a4,a5,1050 <vprintfmt+0x618>
     fd0:	f8144783          	lbu	a5,-127(s0)
     fd4:	00078c63          	beqz	a5,fec <vprintfmt+0x5b4>
     fd8:	f4843783          	ld	a5,-184(s0)
     fdc:	00878713          	addi	a4,a5,8
     fe0:	f4e43423          	sd	a4,-184(s0)
     fe4:	0007b783          	ld	a5,0(a5)
     fe8:	0140006f          	j	ffc <vprintfmt+0x5c4>
     fec:	f4843783          	ld	a5,-184(s0)
     ff0:	00878713          	addi	a4,a5,8
     ff4:	f4e43423          	sd	a4,-184(s0)
     ff8:	0007a783          	lw	a5,0(a5)
     ffc:	faf43423          	sd	a5,-88(s0)
    1000:	fa843583          	ld	a1,-88(s0)
    1004:	f5043783          	ld	a5,-176(s0)
    1008:	0007c783          	lbu	a5,0(a5)
    100c:	0007871b          	sext.w	a4,a5
    1010:	07500793          	li	a5,117
    1014:	40f707b3          	sub	a5,a4,a5
    1018:	00f037b3          	snez	a5,a5
    101c:	0ff7f793          	zext.b	a5,a5
    1020:	f8040713          	addi	a4,s0,-128
    1024:	00070693          	mv	a3,a4
    1028:	00078613          	mv	a2,a5
    102c:	f5843503          	ld	a0,-168(s0)
    1030:	fffff097          	auipc	ra,0xfffff
    1034:	6fc080e7          	jalr	1788(ra) # 72c <print_dec_int>
    1038:	00050793          	mv	a5,a0
    103c:	fec42703          	lw	a4,-20(s0)
    1040:	00f707bb          	addw	a5,a4,a5
    1044:	fef42623          	sw	a5,-20(s0)
    1048:	f8040023          	sb	zero,-128(s0)
    104c:	1bc0006f          	j	1208 <vprintfmt+0x7d0>
    1050:	f5043783          	ld	a5,-176(s0)
    1054:	0007c783          	lbu	a5,0(a5)
    1058:	00078713          	mv	a4,a5
    105c:	06e00793          	li	a5,110
    1060:	04f71c63          	bne	a4,a5,10b8 <vprintfmt+0x680>
    1064:	f8144783          	lbu	a5,-127(s0)
    1068:	02078463          	beqz	a5,1090 <vprintfmt+0x658>
    106c:	f4843783          	ld	a5,-184(s0)
    1070:	00878713          	addi	a4,a5,8
    1074:	f4e43423          	sd	a4,-184(s0)
    1078:	0007b783          	ld	a5,0(a5)
    107c:	faf43823          	sd	a5,-80(s0)
    1080:	fec42703          	lw	a4,-20(s0)
    1084:	fb043783          	ld	a5,-80(s0)
    1088:	00e7b023          	sd	a4,0(a5)
    108c:	0240006f          	j	10b0 <vprintfmt+0x678>
    1090:	f4843783          	ld	a5,-184(s0)
    1094:	00878713          	addi	a4,a5,8
    1098:	f4e43423          	sd	a4,-184(s0)
    109c:	0007b783          	ld	a5,0(a5)
    10a0:	faf43c23          	sd	a5,-72(s0)
    10a4:	fb843783          	ld	a5,-72(s0)
    10a8:	fec42703          	lw	a4,-20(s0)
    10ac:	00e7a023          	sw	a4,0(a5)
    10b0:	f8040023          	sb	zero,-128(s0)
    10b4:	1540006f          	j	1208 <vprintfmt+0x7d0>
    10b8:	f5043783          	ld	a5,-176(s0)
    10bc:	0007c783          	lbu	a5,0(a5)
    10c0:	00078713          	mv	a4,a5
    10c4:	07300793          	li	a5,115
    10c8:	04f71063          	bne	a4,a5,1108 <vprintfmt+0x6d0>
    10cc:	f4843783          	ld	a5,-184(s0)
    10d0:	00878713          	addi	a4,a5,8
    10d4:	f4e43423          	sd	a4,-184(s0)
    10d8:	0007b783          	ld	a5,0(a5)
    10dc:	fcf43023          	sd	a5,-64(s0)
    10e0:	fc043583          	ld	a1,-64(s0)
    10e4:	f5843503          	ld	a0,-168(s0)
    10e8:	fffff097          	auipc	ra,0xfffff
    10ec:	5bc080e7          	jalr	1468(ra) # 6a4 <puts_wo_nl>
    10f0:	00050793          	mv	a5,a0
    10f4:	fec42703          	lw	a4,-20(s0)
    10f8:	00f707bb          	addw	a5,a4,a5
    10fc:	fef42623          	sw	a5,-20(s0)
    1100:	f8040023          	sb	zero,-128(s0)
    1104:	1040006f          	j	1208 <vprintfmt+0x7d0>
    1108:	f5043783          	ld	a5,-176(s0)
    110c:	0007c783          	lbu	a5,0(a5)
    1110:	00078713          	mv	a4,a5
    1114:	06300793          	li	a5,99
    1118:	02f71e63          	bne	a4,a5,1154 <vprintfmt+0x71c>
    111c:	f4843783          	ld	a5,-184(s0)
    1120:	00878713          	addi	a4,a5,8
    1124:	f4e43423          	sd	a4,-184(s0)
    1128:	0007a783          	lw	a5,0(a5)
    112c:	fcf42623          	sw	a5,-52(s0)
    1130:	fcc42703          	lw	a4,-52(s0)
    1134:	f5843783          	ld	a5,-168(s0)
    1138:	00070513          	mv	a0,a4
    113c:	000780e7          	jalr	a5
    1140:	fec42783          	lw	a5,-20(s0)
    1144:	0017879b          	addiw	a5,a5,1
    1148:	fef42623          	sw	a5,-20(s0)
    114c:	f8040023          	sb	zero,-128(s0)
    1150:	0b80006f          	j	1208 <vprintfmt+0x7d0>
    1154:	f5043783          	ld	a5,-176(s0)
    1158:	0007c783          	lbu	a5,0(a5)
    115c:	00078713          	mv	a4,a5
    1160:	02500793          	li	a5,37
    1164:	02f71263          	bne	a4,a5,1188 <vprintfmt+0x750>
    1168:	f5843783          	ld	a5,-168(s0)
    116c:	02500513          	li	a0,37
    1170:	000780e7          	jalr	a5
    1174:	fec42783          	lw	a5,-20(s0)
    1178:	0017879b          	addiw	a5,a5,1
    117c:	fef42623          	sw	a5,-20(s0)
    1180:	f8040023          	sb	zero,-128(s0)
    1184:	0840006f          	j	1208 <vprintfmt+0x7d0>
    1188:	f5043783          	ld	a5,-176(s0)
    118c:	0007c783          	lbu	a5,0(a5)
    1190:	0007871b          	sext.w	a4,a5
    1194:	f5843783          	ld	a5,-168(s0)
    1198:	00070513          	mv	a0,a4
    119c:	000780e7          	jalr	a5
    11a0:	fec42783          	lw	a5,-20(s0)
    11a4:	0017879b          	addiw	a5,a5,1
    11a8:	fef42623          	sw	a5,-20(s0)
    11ac:	f8040023          	sb	zero,-128(s0)
    11b0:	0580006f          	j	1208 <vprintfmt+0x7d0>
    11b4:	f5043783          	ld	a5,-176(s0)
    11b8:	0007c783          	lbu	a5,0(a5)
    11bc:	00078713          	mv	a4,a5
    11c0:	02500793          	li	a5,37
    11c4:	02f71063          	bne	a4,a5,11e4 <vprintfmt+0x7ac>
    11c8:	f8043023          	sd	zero,-128(s0)
    11cc:	f8043423          	sd	zero,-120(s0)
    11d0:	00100793          	li	a5,1
    11d4:	f8f40023          	sb	a5,-128(s0)
    11d8:	fff00793          	li	a5,-1
    11dc:	f8f42623          	sw	a5,-116(s0)
    11e0:	0280006f          	j	1208 <vprintfmt+0x7d0>
    11e4:	f5043783          	ld	a5,-176(s0)
    11e8:	0007c783          	lbu	a5,0(a5)
    11ec:	0007871b          	sext.w	a4,a5
    11f0:	f5843783          	ld	a5,-168(s0)
    11f4:	00070513          	mv	a0,a4
    11f8:	000780e7          	jalr	a5
    11fc:	fec42783          	lw	a5,-20(s0)
    1200:	0017879b          	addiw	a5,a5,1
    1204:	fef42623          	sw	a5,-20(s0)
    1208:	f5043783          	ld	a5,-176(s0)
    120c:	00178793          	addi	a5,a5,1
    1210:	f4f43823          	sd	a5,-176(s0)
    1214:	f5043783          	ld	a5,-176(s0)
    1218:	0007c783          	lbu	a5,0(a5)
    121c:	840794e3          	bnez	a5,a64 <vprintfmt+0x2c>
    1220:	fec42783          	lw	a5,-20(s0)
    1224:	00078513          	mv	a0,a5
    1228:	0b813083          	ld	ra,184(sp)
    122c:	0b013403          	ld	s0,176(sp)
    1230:	0c010113          	addi	sp,sp,192
    1234:	00008067          	ret

Disassembly of section .text.printf:

0000000000001238 <printf>:
    1238:	f8010113          	addi	sp,sp,-128
    123c:	02113c23          	sd	ra,56(sp)
    1240:	02813823          	sd	s0,48(sp)
    1244:	04010413          	addi	s0,sp,64
    1248:	fca43423          	sd	a0,-56(s0)
    124c:	00b43423          	sd	a1,8(s0)
    1250:	00c43823          	sd	a2,16(s0)
    1254:	00d43c23          	sd	a3,24(s0)
    1258:	02e43023          	sd	a4,32(s0)
    125c:	02f43423          	sd	a5,40(s0)
    1260:	03043823          	sd	a6,48(s0)
    1264:	03143c23          	sd	a7,56(s0)
    1268:	fe042623          	sw	zero,-20(s0)
    126c:	04040793          	addi	a5,s0,64
    1270:	fcf43023          	sd	a5,-64(s0)
    1274:	fc043783          	ld	a5,-64(s0)
    1278:	fc878793          	addi	a5,a5,-56
    127c:	fcf43823          	sd	a5,-48(s0)
    1280:	fd043783          	ld	a5,-48(s0)
    1284:	00078613          	mv	a2,a5
    1288:	fc843583          	ld	a1,-56(s0)
    128c:	fffff517          	auipc	a0,0xfffff
    1290:	0e050513          	addi	a0,a0,224 # 36c <putc>
    1294:	fffff097          	auipc	ra,0xfffff
    1298:	7a4080e7          	jalr	1956(ra) # a38 <vprintfmt>
    129c:	00050793          	mv	a5,a0
    12a0:	fef42623          	sw	a5,-20(s0)
    12a4:	00100793          	li	a5,1
    12a8:	fef43023          	sd	a5,-32(s0)
    12ac:	00002797          	auipc	a5,0x2
    12b0:	3a478793          	addi	a5,a5,932 # 3650 <tail>
    12b4:	0007a783          	lw	a5,0(a5)
    12b8:	0017871b          	addiw	a4,a5,1
    12bc:	0007069b          	sext.w	a3,a4
    12c0:	00002717          	auipc	a4,0x2
    12c4:	39070713          	addi	a4,a4,912 # 3650 <tail>
    12c8:	00d72023          	sw	a3,0(a4)
    12cc:	00002717          	auipc	a4,0x2
    12d0:	38c70713          	addi	a4,a4,908 # 3658 <buffer>
    12d4:	00f707b3          	add	a5,a4,a5
    12d8:	00078023          	sb	zero,0(a5)
    12dc:	00002797          	auipc	a5,0x2
    12e0:	37478793          	addi	a5,a5,884 # 3650 <tail>
    12e4:	0007a603          	lw	a2,0(a5)
    12e8:	fe043703          	ld	a4,-32(s0)
    12ec:	00002697          	auipc	a3,0x2
    12f0:	36c68693          	addi	a3,a3,876 # 3658 <buffer>
    12f4:	fd843783          	ld	a5,-40(s0)
    12f8:	04000893          	li	a7,64
    12fc:	00070513          	mv	a0,a4
    1300:	00068593          	mv	a1,a3
    1304:	00060613          	mv	a2,a2
    1308:	00000073          	ecall
    130c:	00050793          	mv	a5,a0
    1310:	fcf43c23          	sd	a5,-40(s0)
    1314:	00002797          	auipc	a5,0x2
    1318:	33c78793          	addi	a5,a5,828 # 3650 <tail>
    131c:	0007a023          	sw	zero,0(a5)
    1320:	fec42783          	lw	a5,-20(s0)
    1324:	00078513          	mv	a0,a5
    1328:	03813083          	ld	ra,56(sp)
    132c:	03013403          	ld	s0,48(sp)
    1330:	08010113          	addi	sp,sp,128
    1334:	00008067          	ret
