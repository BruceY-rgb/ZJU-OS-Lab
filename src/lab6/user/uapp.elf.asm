
uapp.elf:     file format elf64-littleriscv


Disassembly of section .text.init:

0000000000000000 <_start>:
   0:	1b50006f          	j	9b4 <main>

Disassembly of section .text.atoi:

0000000000000004 <atoi>:
   4:	fd010113          	addi	sp,sp,-48
   8:	02113423          	sd	ra,40(sp)
   c:	02813023          	sd	s0,32(sp)
  10:	03010413          	addi	s0,sp,48
  14:	fca43c23          	sd	a0,-40(s0)
  18:	fe042623          	sw	zero,-20(s0)
  1c:	fd843503          	ld	a0,-40(s0)
  20:	281010ef          	jal	1aa0 <strlen>
  24:	00050793          	mv	a5,a0
  28:	fef42223          	sw	a5,-28(s0)
  2c:	fe042423          	sw	zero,-24(s0)
  30:	0500006f          	j	80 <atoi+0x7c>
  34:	fec42783          	lw	a5,-20(s0)
  38:	00078713          	mv	a4,a5
  3c:	00070793          	mv	a5,a4
  40:	0027979b          	slliw	a5,a5,0x2
  44:	00e787bb          	addw	a5,a5,a4
  48:	0017979b          	slliw	a5,a5,0x1
  4c:	0007871b          	sext.w	a4,a5
  50:	fe842783          	lw	a5,-24(s0)
  54:	fd843683          	ld	a3,-40(s0)
  58:	00f687b3          	add	a5,a3,a5
  5c:	0007c783          	lbu	a5,0(a5)
  60:	0007879b          	sext.w	a5,a5
  64:	00f707bb          	addw	a5,a4,a5
  68:	0007879b          	sext.w	a5,a5
  6c:	fd07879b          	addiw	a5,a5,-48
  70:	fef42623          	sw	a5,-20(s0)
  74:	fe842783          	lw	a5,-24(s0)
  78:	0017879b          	addiw	a5,a5,1
  7c:	fef42423          	sw	a5,-24(s0)
  80:	fe842783          	lw	a5,-24(s0)
  84:	00078713          	mv	a4,a5
  88:	fe442783          	lw	a5,-28(s0)
  8c:	0007071b          	sext.w	a4,a4
  90:	0007879b          	sext.w	a5,a5
  94:	faf740e3          	blt	a4,a5,34 <atoi+0x30>
  98:	fec42783          	lw	a5,-20(s0)
  9c:	00078513          	mv	a0,a5
  a0:	02813083          	ld	ra,40(sp)
  a4:	02013403          	ld	s0,32(sp)
  a8:	03010113          	addi	sp,sp,48
  ac:	00008067          	ret

Disassembly of section .text.get_param:

00000000000000b0 <get_param>:
  b0:	fd010113          	addi	sp,sp,-48
  b4:	02813423          	sd	s0,40(sp)
  b8:	03010413          	addi	s0,sp,48
  bc:	fca43c23          	sd	a0,-40(s0)
  c0:	0100006f          	j	d0 <get_param+0x20>
  c4:	fd843783          	ld	a5,-40(s0)
  c8:	00178793          	addi	a5,a5,1
  cc:	fcf43c23          	sd	a5,-40(s0)
  d0:	fd843783          	ld	a5,-40(s0)
  d4:	0007c783          	lbu	a5,0(a5)
  d8:	00078713          	mv	a4,a5
  dc:	02000793          	li	a5,32
  e0:	fef702e3          	beq	a4,a5,c4 <get_param+0x14>
  e4:	fe042623          	sw	zero,-20(s0)
  e8:	0300006f          	j	118 <get_param+0x68>
  ec:	fd843703          	ld	a4,-40(s0)
  f0:	00170793          	addi	a5,a4,1
  f4:	fcf43c23          	sd	a5,-40(s0)
  f8:	fec42783          	lw	a5,-20(s0)
  fc:	0017869b          	addiw	a3,a5,1
 100:	fed42623          	sw	a3,-20(s0)
 104:	00074703          	lbu	a4,0(a4)
 108:	00002697          	auipc	a3,0x2
 10c:	0e068693          	addi	a3,a3,224 # 21e8 <string_buf>
 110:	00f687b3          	add	a5,a3,a5
 114:	00e78023          	sb	a4,0(a5)
 118:	fd843783          	ld	a5,-40(s0)
 11c:	0007c783          	lbu	a5,0(a5)
 120:	00078c63          	beqz	a5,138 <get_param+0x88>
 124:	fd843783          	ld	a5,-40(s0)
 128:	0007c783          	lbu	a5,0(a5)
 12c:	00078713          	mv	a4,a5
 130:	02000793          	li	a5,32
 134:	faf71ce3          	bne	a4,a5,ec <get_param+0x3c>
 138:	00002717          	auipc	a4,0x2
 13c:	0b070713          	addi	a4,a4,176 # 21e8 <string_buf>
 140:	fec42783          	lw	a5,-20(s0)
 144:	00f707b3          	add	a5,a4,a5
 148:	00078023          	sb	zero,0(a5)
 14c:	00002797          	auipc	a5,0x2
 150:	09c78793          	addi	a5,a5,156 # 21e8 <string_buf>
 154:	00078513          	mv	a0,a5
 158:	02813403          	ld	s0,40(sp)
 15c:	03010113          	addi	sp,sp,48
 160:	00008067          	ret

Disassembly of section .text.get_string:

0000000000000164 <get_string>:
 164:	fd010113          	addi	sp,sp,-48
 168:	02113423          	sd	ra,40(sp)
 16c:	02813023          	sd	s0,32(sp)
 170:	03010413          	addi	s0,sp,48
 174:	fca43c23          	sd	a0,-40(s0)
 178:	0100006f          	j	188 <get_string+0x24>
 17c:	fd843783          	ld	a5,-40(s0)
 180:	00178793          	addi	a5,a5,1
 184:	fcf43c23          	sd	a5,-40(s0)
 188:	fd843783          	ld	a5,-40(s0)
 18c:	0007c783          	lbu	a5,0(a5)
 190:	00078713          	mv	a4,a5
 194:	02000793          	li	a5,32
 198:	fef702e3          	beq	a4,a5,17c <get_string+0x18>
 19c:	fd843783          	ld	a5,-40(s0)
 1a0:	0007c783          	lbu	a5,0(a5)
 1a4:	00078713          	mv	a4,a5
 1a8:	02200793          	li	a5,34
 1ac:	06f71c63          	bne	a4,a5,224 <get_string+0xc0>
 1b0:	fd843783          	ld	a5,-40(s0)
 1b4:	00178793          	addi	a5,a5,1
 1b8:	fcf43c23          	sd	a5,-40(s0)
 1bc:	fe042623          	sw	zero,-20(s0)
 1c0:	0300006f          	j	1f0 <get_string+0x8c>
 1c4:	fd843703          	ld	a4,-40(s0)
 1c8:	00170793          	addi	a5,a4,1
 1cc:	fcf43c23          	sd	a5,-40(s0)
 1d0:	fec42783          	lw	a5,-20(s0)
 1d4:	0017869b          	addiw	a3,a5,1
 1d8:	fed42623          	sw	a3,-20(s0)
 1dc:	00074703          	lbu	a4,0(a4)
 1e0:	00002697          	auipc	a3,0x2
 1e4:	00868693          	addi	a3,a3,8 # 21e8 <string_buf>
 1e8:	00f687b3          	add	a5,a3,a5
 1ec:	00e78023          	sb	a4,0(a5)
 1f0:	fd843783          	ld	a5,-40(s0)
 1f4:	0007c783          	lbu	a5,0(a5)
 1f8:	00078713          	mv	a4,a5
 1fc:	02200793          	li	a5,34
 200:	fcf712e3          	bne	a4,a5,1c4 <get_string+0x60>
 204:	00002717          	auipc	a4,0x2
 208:	fe470713          	addi	a4,a4,-28 # 21e8 <string_buf>
 20c:	fec42783          	lw	a5,-20(s0)
 210:	00f707b3          	add	a5,a4,a5
 214:	00078023          	sb	zero,0(a5)
 218:	00002797          	auipc	a5,0x2
 21c:	fd078793          	addi	a5,a5,-48 # 21e8 <string_buf>
 220:	0100006f          	j	230 <get_string+0xcc>
 224:	fd843503          	ld	a0,-40(s0)
 228:	e89ff0ef          	jal	b0 <get_param>
 22c:	00050793          	mv	a5,a0
 230:	00078513          	mv	a0,a5
 234:	02813083          	ld	ra,40(sp)
 238:	02013403          	ld	s0,32(sp)
 23c:	03010113          	addi	sp,sp,48
 240:	00008067          	ret

Disassembly of section .text.parse_cmd:

0000000000000244 <parse_cmd>:
 244:	c9010113          	addi	sp,sp,-880
 248:	36113423          	sd	ra,872(sp)
 24c:	36813023          	sd	s0,864(sp)
 250:	34913c23          	sd	s1,856(sp)
 254:	35213823          	sd	s2,848(sp)
 258:	35313423          	sd	s3,840(sp)
 25c:	35413023          	sd	s4,832(sp)
 260:	33513c23          	sd	s5,824(sp)
 264:	33613823          	sd	s6,816(sp)
 268:	33713423          	sd	s7,808(sp)
 26c:	33813023          	sd	s8,800(sp)
 270:	31913c23          	sd	s9,792(sp)
 274:	31a13823          	sd	s10,784(sp)
 278:	31b13423          	sd	s11,776(sp)
 27c:	37010413          	addi	s0,sp,880
 280:	d0a43423          	sd	a0,-760(s0)
 284:	00058793          	mv	a5,a1
 288:	d0f42223          	sw	a5,-764(s0)
 28c:	d0843783          	ld	a5,-760(s0)
 290:	0007c783          	lbu	a5,0(a5)
 294:	00078713          	mv	a4,a5
 298:	06500793          	li	a5,101
 29c:	0af71863          	bne	a4,a5,34c <parse_cmd+0x108>
 2a0:	d0843783          	ld	a5,-760(s0)
 2a4:	00178793          	addi	a5,a5,1
 2a8:	0007c783          	lbu	a5,0(a5)
 2ac:	00078713          	mv	a4,a5
 2b0:	06300793          	li	a5,99
 2b4:	08f71c63          	bne	a4,a5,34c <parse_cmd+0x108>
 2b8:	d0843783          	ld	a5,-760(s0)
 2bc:	00278793          	addi	a5,a5,2
 2c0:	0007c783          	lbu	a5,0(a5)
 2c4:	00078713          	mv	a4,a5
 2c8:	06800793          	li	a5,104
 2cc:	08f71063          	bne	a4,a5,34c <parse_cmd+0x108>
 2d0:	d0843783          	ld	a5,-760(s0)
 2d4:	00378793          	addi	a5,a5,3
 2d8:	0007c783          	lbu	a5,0(a5)
 2dc:	00078713          	mv	a4,a5
 2e0:	06f00793          	li	a5,111
 2e4:	06f71463          	bne	a4,a5,34c <parse_cmd+0x108>
 2e8:	d0843783          	ld	a5,-760(s0)
 2ec:	00478793          	addi	a5,a5,4
 2f0:	d0f43423          	sd	a5,-760(s0)
 2f4:	d0843503          	ld	a0,-760(s0)
 2f8:	e6dff0ef          	jal	164 <get_string>
 2fc:	f6a43823          	sd	a0,-144(s0)
 300:	f7043503          	ld	a0,-144(s0)
 304:	79c010ef          	jal	1aa0 <strlen>
 308:	00050793          	mv	a5,a0
 30c:	d0f42223          	sw	a5,-764(s0)
 310:	d0442783          	lw	a5,-764(s0)
 314:	d0843703          	ld	a4,-760(s0)
 318:	00f707b3          	add	a5,a4,a5
 31c:	d0f43423          	sd	a5,-760(s0)
 320:	d0442783          	lw	a5,-764(s0)
 324:	00078613          	mv	a2,a5
 328:	f7043583          	ld	a1,-144(s0)
 32c:	00100513          	li	a0,1
 330:	7bc010ef          	jal	1aec <write>
 334:	00100613          	li	a2,1
 338:	00002597          	auipc	a1,0x2
 33c:	ab058593          	addi	a1,a1,-1360 # 1de8 <lseek+0x74>
 340:	00100513          	li	a0,1
 344:	7a8010ef          	jal	1aec <write>
 348:	62c0006f          	j	974 <parse_cmd+0x730>
 34c:	d0843783          	ld	a5,-760(s0)
 350:	0007c783          	lbu	a5,0(a5)
 354:	00078713          	mv	a4,a5
 358:	06300793          	li	a5,99
 35c:	16f71663          	bne	a4,a5,4c8 <parse_cmd+0x284>
 360:	d0843783          	ld	a5,-760(s0)
 364:	00178793          	addi	a5,a5,1
 368:	0007c783          	lbu	a5,0(a5)
 36c:	00078713          	mv	a4,a5
 370:	06100793          	li	a5,97
 374:	14f71a63          	bne	a4,a5,4c8 <parse_cmd+0x284>
 378:	d0843783          	ld	a5,-760(s0)
 37c:	00278793          	addi	a5,a5,2
 380:	0007c783          	lbu	a5,0(a5)
 384:	00078713          	mv	a4,a5
 388:	07400793          	li	a5,116
 38c:	12f71e63          	bne	a4,a5,4c8 <parse_cmd+0x284>
 390:	d0843783          	ld	a5,-760(s0)
 394:	00378793          	addi	a5,a5,3
 398:	00078513          	mv	a0,a5
 39c:	d15ff0ef          	jal	b0 <get_param>
 3a0:	f6a43423          	sd	a0,-152(s0)
 3a4:	00100593          	li	a1,1
 3a8:	f6843503          	ld	a0,-152(s0)
 3ac:	135010ef          	jal	1ce0 <open>
 3b0:	00050793          	mv	a5,a0
 3b4:	f6f42223          	sw	a5,-156(s0)
 3b8:	f6442783          	lw	a5,-156(s0)
 3bc:	0007871b          	sext.w	a4,a5
 3c0:	fff00793          	li	a5,-1
 3c4:	00f71c63          	bne	a4,a5,3dc <parse_cmd+0x198>
 3c8:	f6843583          	ld	a1,-152(s0)
 3cc:	00002517          	auipc	a0,0x2
 3d0:	a2450513          	addi	a0,a0,-1500 # 1df0 <lseek+0x7c>
 3d4:	5cc010ef          	jal	19a0 <printf>
 3d8:	59c0006f          	j	974 <parse_cmd+0x730>
 3dc:	d1840713          	addi	a4,s0,-744
 3e0:	f6442783          	lw	a5,-156(s0)
 3e4:	1fd00613          	li	a2,509
 3e8:	00070593          	mv	a1,a4
 3ec:	00078513          	mv	a0,a5
 3f0:	021010ef          	jal	1c10 <read>
 3f4:	00050793          	mv	a5,a0
 3f8:	f6f42023          	sw	a5,-160(s0)
 3fc:	f6042783          	lw	a5,-160(s0)
 400:	0007879b          	sext.w	a5,a5
 404:	02079263          	bnez	a5,428 <parse_cmd+0x1e4>
 408:	f8f44783          	lbu	a5,-113(s0)
 40c:	0ff7f713          	zext.b	a4,a5
 410:	00a00793          	li	a5,10
 414:	0af70063          	beq	a4,a5,4b4 <parse_cmd+0x270>
 418:	00002517          	auipc	a0,0x2
 41c:	9f050513          	addi	a0,a0,-1552 # 1e08 <lseek+0x94>
 420:	580010ef          	jal	19a0 <printf>
 424:	0900006f          	j	4b4 <parse_cmd+0x270>
 428:	f8042423          	sw	zero,-120(s0)
 42c:	06c0006f          	j	498 <parse_cmd+0x254>
 430:	f8842783          	lw	a5,-120(s0)
 434:	f9078793          	addi	a5,a5,-112
 438:	008787b3          	add	a5,a5,s0
 43c:	d887c783          	lbu	a5,-632(a5)
 440:	00079e63          	bnez	a5,45c <parse_cmd+0x218>
 444:	00100613          	li	a2,1
 448:	00002597          	auipc	a1,0x2
 44c:	9c858593          	addi	a1,a1,-1592 # 1e10 <lseek+0x9c>
 450:	00100513          	li	a0,1
 454:	698010ef          	jal	1aec <write>
 458:	0200006f          	j	478 <parse_cmd+0x234>
 45c:	d1840713          	addi	a4,s0,-744
 460:	f8842783          	lw	a5,-120(s0)
 464:	00f707b3          	add	a5,a4,a5
 468:	00100613          	li	a2,1
 46c:	00078593          	mv	a1,a5
 470:	00100513          	li	a0,1
 474:	678010ef          	jal	1aec <write>
 478:	f8842783          	lw	a5,-120(s0)
 47c:	f9078793          	addi	a5,a5,-112
 480:	008787b3          	add	a5,a5,s0
 484:	d887c783          	lbu	a5,-632(a5)
 488:	f8f407a3          	sb	a5,-113(s0)
 48c:	f8842783          	lw	a5,-120(s0)
 490:	0017879b          	addiw	a5,a5,1
 494:	f8f42423          	sw	a5,-120(s0)
 498:	f8842783          	lw	a5,-120(s0)
 49c:	00078713          	mv	a4,a5
 4a0:	f6042783          	lw	a5,-160(s0)
 4a4:	0007071b          	sext.w	a4,a4
 4a8:	0007879b          	sext.w	a5,a5
 4ac:	f8f742e3          	blt	a4,a5,430 <parse_cmd+0x1ec>
 4b0:	f2dff06f          	j	3dc <parse_cmd+0x198>
 4b4:	00000013          	nop
 4b8:	f6442783          	lw	a5,-156(s0)
 4bc:	00078513          	mv	a0,a5
 4c0:	069010ef          	jal	1d28 <close>
 4c4:	4b00006f          	j	974 <parse_cmd+0x730>
 4c8:	d0843783          	ld	a5,-760(s0)
 4cc:	0007c783          	lbu	a5,0(a5)
 4d0:	00078713          	mv	a4,a5
 4d4:	06500793          	li	a5,101
 4d8:	48f71663          	bne	a4,a5,964 <parse_cmd+0x720>
 4dc:	d0843783          	ld	a5,-760(s0)
 4e0:	00178793          	addi	a5,a5,1
 4e4:	0007c783          	lbu	a5,0(a5)
 4e8:	00078713          	mv	a4,a5
 4ec:	06400793          	li	a5,100
 4f0:	46f71a63          	bne	a4,a5,964 <parse_cmd+0x720>
 4f4:	d0843783          	ld	a5,-760(s0)
 4f8:	00278793          	addi	a5,a5,2
 4fc:	0007c783          	lbu	a5,0(a5)
 500:	00078713          	mv	a4,a5
 504:	06900793          	li	a5,105
 508:	44f71e63          	bne	a4,a5,964 <parse_cmd+0x720>
 50c:	d0843783          	ld	a5,-760(s0)
 510:	00378793          	addi	a5,a5,3
 514:	0007c783          	lbu	a5,0(a5)
 518:	00078713          	mv	a4,a5
 51c:	07400793          	li	a5,116
 520:	44f71263          	bne	a4,a5,964 <parse_cmd+0x720>
 524:	00010793          	mv	a5,sp
 528:	00078493          	mv	s1,a5
 52c:	d0843783          	ld	a5,-760(s0)
 530:	00478793          	addi	a5,a5,4
 534:	d0f43423          	sd	a5,-760(s0)
 538:	0100006f          	j	548 <parse_cmd+0x304>
 53c:	d0843783          	ld	a5,-760(s0)
 540:	00178793          	addi	a5,a5,1
 544:	d0f43423          	sd	a5,-760(s0)
 548:	d0843783          	ld	a5,-760(s0)
 54c:	0007c783          	lbu	a5,0(a5)
 550:	00078713          	mv	a4,a5
 554:	02000793          	li	a5,32
 558:	00f71863          	bne	a4,a5,568 <parse_cmd+0x324>
 55c:	d0843783          	ld	a5,-760(s0)
 560:	0007c783          	lbu	a5,0(a5)
 564:	fc079ce3          	bnez	a5,53c <parse_cmd+0x2f8>
 568:	d0843503          	ld	a0,-760(s0)
 56c:	b45ff0ef          	jal	b0 <get_param>
 570:	f4a43c23          	sd	a0,-168(s0)
 574:	f5843503          	ld	a0,-168(s0)
 578:	528010ef          	jal	1aa0 <strlen>
 57c:	00050793          	mv	a5,a0
 580:	f4f42a23          	sw	a5,-172(s0)
 584:	f5442783          	lw	a5,-172(s0)
 588:	0017879b          	addiw	a5,a5,1
 58c:	0007879b          	sext.w	a5,a5
 590:	00078713          	mv	a4,a5
 594:	fff70713          	addi	a4,a4,-1
 598:	f4e43423          	sd	a4,-184(s0)
 59c:	00078713          	mv	a4,a5
 5a0:	cee43823          	sd	a4,-784(s0)
 5a4:	ce043c23          	sd	zero,-776(s0)
 5a8:	cf043703          	ld	a4,-784(s0)
 5ac:	03d75713          	srli	a4,a4,0x3d
 5b0:	cf843683          	ld	a3,-776(s0)
 5b4:	00369693          	slli	a3,a3,0x3
 5b8:	c8d43c23          	sd	a3,-872(s0)
 5bc:	c9843683          	ld	a3,-872(s0)
 5c0:	00d76733          	or	a4,a4,a3
 5c4:	c8e43c23          	sd	a4,-872(s0)
 5c8:	cf043703          	ld	a4,-784(s0)
 5cc:	00371713          	slli	a4,a4,0x3
 5d0:	c8e43823          	sd	a4,-880(s0)
 5d4:	00078713          	mv	a4,a5
 5d8:	cee43023          	sd	a4,-800(s0)
 5dc:	ce043423          	sd	zero,-792(s0)
 5e0:	ce043703          	ld	a4,-800(s0)
 5e4:	03d75713          	srli	a4,a4,0x3d
 5e8:	ce843683          	ld	a3,-792(s0)
 5ec:	00369d93          	slli	s11,a3,0x3
 5f0:	01b76db3          	or	s11,a4,s11
 5f4:	ce043703          	ld	a4,-800(s0)
 5f8:	00371d13          	slli	s10,a4,0x3
 5fc:	00f78793          	addi	a5,a5,15
 600:	0047d793          	srli	a5,a5,0x4
 604:	00479793          	slli	a5,a5,0x4
 608:	40f10133          	sub	sp,sp,a5
 60c:	00010793          	mv	a5,sp
 610:	00078793          	mv	a5,a5
 614:	f4f43023          	sd	a5,-192(s0)
 618:	f8042223          	sw	zero,-124(s0)
 61c:	0300006f          	j	64c <parse_cmd+0x408>
 620:	f8442783          	lw	a5,-124(s0)
 624:	f5843703          	ld	a4,-168(s0)
 628:	00f707b3          	add	a5,a4,a5
 62c:	0007c703          	lbu	a4,0(a5)
 630:	f4043683          	ld	a3,-192(s0)
 634:	f8442783          	lw	a5,-124(s0)
 638:	00f687b3          	add	a5,a3,a5
 63c:	00e78023          	sb	a4,0(a5)
 640:	f8442783          	lw	a5,-124(s0)
 644:	0017879b          	addiw	a5,a5,1
 648:	f8f42223          	sw	a5,-124(s0)
 64c:	f8442783          	lw	a5,-124(s0)
 650:	00078713          	mv	a4,a5
 654:	f5442783          	lw	a5,-172(s0)
 658:	0007071b          	sext.w	a4,a4
 65c:	0007879b          	sext.w	a5,a5
 660:	fcf740e3          	blt	a4,a5,620 <parse_cmd+0x3dc>
 664:	f4043703          	ld	a4,-192(s0)
 668:	f5442783          	lw	a5,-172(s0)
 66c:	00f707b3          	add	a5,a4,a5
 670:	00078023          	sb	zero,0(a5)
 674:	f5442783          	lw	a5,-172(s0)
 678:	d0843703          	ld	a4,-760(s0)
 67c:	00f707b3          	add	a5,a4,a5
 680:	d0f43423          	sd	a5,-760(s0)
 684:	0100006f          	j	694 <parse_cmd+0x450>
 688:	d0843783          	ld	a5,-760(s0)
 68c:	00178793          	addi	a5,a5,1
 690:	d0f43423          	sd	a5,-760(s0)
 694:	d0843783          	ld	a5,-760(s0)
 698:	0007c783          	lbu	a5,0(a5)
 69c:	00078713          	mv	a4,a5
 6a0:	02000793          	li	a5,32
 6a4:	00f71863          	bne	a4,a5,6b4 <parse_cmd+0x470>
 6a8:	d0843783          	ld	a5,-760(s0)
 6ac:	0007c783          	lbu	a5,0(a5)
 6b0:	fc079ce3          	bnez	a5,688 <parse_cmd+0x444>
 6b4:	d0843503          	ld	a0,-760(s0)
 6b8:	9f9ff0ef          	jal	b0 <get_param>
 6bc:	f4a43c23          	sd	a0,-168(s0)
 6c0:	f5843503          	ld	a0,-168(s0)
 6c4:	3dc010ef          	jal	1aa0 <strlen>
 6c8:	00050793          	mv	a5,a0
 6cc:	f4f42a23          	sw	a5,-172(s0)
 6d0:	f5442783          	lw	a5,-172(s0)
 6d4:	0017879b          	addiw	a5,a5,1
 6d8:	0007879b          	sext.w	a5,a5
 6dc:	00078713          	mv	a4,a5
 6e0:	fff70713          	addi	a4,a4,-1
 6e4:	f2e43c23          	sd	a4,-200(s0)
 6e8:	00078713          	mv	a4,a5
 6ec:	cce43823          	sd	a4,-816(s0)
 6f0:	cc043c23          	sd	zero,-808(s0)
 6f4:	cd043703          	ld	a4,-816(s0)
 6f8:	03d75713          	srli	a4,a4,0x3d
 6fc:	cd843683          	ld	a3,-808(s0)
 700:	00369c93          	slli	s9,a3,0x3
 704:	01976cb3          	or	s9,a4,s9
 708:	cd043703          	ld	a4,-816(s0)
 70c:	00371c13          	slli	s8,a4,0x3
 710:	00078713          	mv	a4,a5
 714:	cce43023          	sd	a4,-832(s0)
 718:	cc043423          	sd	zero,-824(s0)
 71c:	cc043703          	ld	a4,-832(s0)
 720:	03d75713          	srli	a4,a4,0x3d
 724:	cc843683          	ld	a3,-824(s0)
 728:	00369b93          	slli	s7,a3,0x3
 72c:	01776bb3          	or	s7,a4,s7
 730:	cc043703          	ld	a4,-832(s0)
 734:	00371b13          	slli	s6,a4,0x3
 738:	00f78793          	addi	a5,a5,15
 73c:	0047d793          	srli	a5,a5,0x4
 740:	00479793          	slli	a5,a5,0x4
 744:	40f10133          	sub	sp,sp,a5
 748:	00010793          	mv	a5,sp
 74c:	00078793          	mv	a5,a5
 750:	f2f43823          	sd	a5,-208(s0)
 754:	f8042023          	sw	zero,-128(s0)
 758:	0300006f          	j	788 <parse_cmd+0x544>
 75c:	f8042783          	lw	a5,-128(s0)
 760:	f5843703          	ld	a4,-168(s0)
 764:	00f707b3          	add	a5,a4,a5
 768:	0007c703          	lbu	a4,0(a5)
 76c:	f3043683          	ld	a3,-208(s0)
 770:	f8042783          	lw	a5,-128(s0)
 774:	00f687b3          	add	a5,a3,a5
 778:	00e78023          	sb	a4,0(a5)
 77c:	f8042783          	lw	a5,-128(s0)
 780:	0017879b          	addiw	a5,a5,1
 784:	f8f42023          	sw	a5,-128(s0)
 788:	f8042783          	lw	a5,-128(s0)
 78c:	00078713          	mv	a4,a5
 790:	f5442783          	lw	a5,-172(s0)
 794:	0007071b          	sext.w	a4,a4
 798:	0007879b          	sext.w	a5,a5
 79c:	fcf740e3          	blt	a4,a5,75c <parse_cmd+0x518>
 7a0:	f3043703          	ld	a4,-208(s0)
 7a4:	f5442783          	lw	a5,-172(s0)
 7a8:	00f707b3          	add	a5,a4,a5
 7ac:	00078023          	sb	zero,0(a5)
 7b0:	f5442783          	lw	a5,-172(s0)
 7b4:	d0843703          	ld	a4,-760(s0)
 7b8:	00f707b3          	add	a5,a4,a5
 7bc:	d0f43423          	sd	a5,-760(s0)
 7c0:	0100006f          	j	7d0 <parse_cmd+0x58c>
 7c4:	d0843783          	ld	a5,-760(s0)
 7c8:	00178793          	addi	a5,a5,1
 7cc:	d0f43423          	sd	a5,-760(s0)
 7d0:	d0843783          	ld	a5,-760(s0)
 7d4:	0007c783          	lbu	a5,0(a5)
 7d8:	00078713          	mv	a4,a5
 7dc:	02000793          	li	a5,32
 7e0:	00f71863          	bne	a4,a5,7f0 <parse_cmd+0x5ac>
 7e4:	d0843783          	ld	a5,-760(s0)
 7e8:	0007c783          	lbu	a5,0(a5)
 7ec:	fc079ce3          	bnez	a5,7c4 <parse_cmd+0x580>
 7f0:	d0843503          	ld	a0,-760(s0)
 7f4:	971ff0ef          	jal	164 <get_string>
 7f8:	f4a43c23          	sd	a0,-168(s0)
 7fc:	f5843503          	ld	a0,-168(s0)
 800:	2a0010ef          	jal	1aa0 <strlen>
 804:	00050793          	mv	a5,a0
 808:	f4f42a23          	sw	a5,-172(s0)
 80c:	f5442783          	lw	a5,-172(s0)
 810:	0017879b          	addiw	a5,a5,1
 814:	0007879b          	sext.w	a5,a5
 818:	00078713          	mv	a4,a5
 81c:	fff70713          	addi	a4,a4,-1
 820:	f2e43423          	sd	a4,-216(s0)
 824:	00078713          	mv	a4,a5
 828:	cae43823          	sd	a4,-848(s0)
 82c:	ca043c23          	sd	zero,-840(s0)
 830:	cb043703          	ld	a4,-848(s0)
 834:	03d75713          	srli	a4,a4,0x3d
 838:	cb843683          	ld	a3,-840(s0)
 83c:	00369a93          	slli	s5,a3,0x3
 840:	01576ab3          	or	s5,a4,s5
 844:	cb043703          	ld	a4,-848(s0)
 848:	00371a13          	slli	s4,a4,0x3
 84c:	00078713          	mv	a4,a5
 850:	cae43023          	sd	a4,-864(s0)
 854:	ca043423          	sd	zero,-856(s0)
 858:	ca043703          	ld	a4,-864(s0)
 85c:	03d75713          	srli	a4,a4,0x3d
 860:	ca843683          	ld	a3,-856(s0)
 864:	00369993          	slli	s3,a3,0x3
 868:	013769b3          	or	s3,a4,s3
 86c:	ca043703          	ld	a4,-864(s0)
 870:	00371913          	slli	s2,a4,0x3
 874:	00f78793          	addi	a5,a5,15
 878:	0047d793          	srli	a5,a5,0x4
 87c:	00479793          	slli	a5,a5,0x4
 880:	40f10133          	sub	sp,sp,a5
 884:	00010793          	mv	a5,sp
 888:	00078793          	mv	a5,a5
 88c:	f2f43023          	sd	a5,-224(s0)
 890:	f6042e23          	sw	zero,-132(s0)
 894:	0300006f          	j	8c4 <parse_cmd+0x680>
 898:	f7c42783          	lw	a5,-132(s0)
 89c:	f5843703          	ld	a4,-168(s0)
 8a0:	00f707b3          	add	a5,a4,a5
 8a4:	0007c703          	lbu	a4,0(a5)
 8a8:	f2043683          	ld	a3,-224(s0)
 8ac:	f7c42783          	lw	a5,-132(s0)
 8b0:	00f687b3          	add	a5,a3,a5
 8b4:	00e78023          	sb	a4,0(a5)
 8b8:	f7c42783          	lw	a5,-132(s0)
 8bc:	0017879b          	addiw	a5,a5,1
 8c0:	f6f42e23          	sw	a5,-132(s0)
 8c4:	f7c42783          	lw	a5,-132(s0)
 8c8:	00078713          	mv	a4,a5
 8cc:	f5442783          	lw	a5,-172(s0)
 8d0:	0007071b          	sext.w	a4,a4
 8d4:	0007879b          	sext.w	a5,a5
 8d8:	fcf740e3          	blt	a4,a5,898 <parse_cmd+0x654>
 8dc:	f2043703          	ld	a4,-224(s0)
 8e0:	f5442783          	lw	a5,-172(s0)
 8e4:	00f707b3          	add	a5,a4,a5
 8e8:	00078023          	sb	zero,0(a5)
 8ec:	f5442783          	lw	a5,-172(s0)
 8f0:	d0843703          	ld	a4,-760(s0)
 8f4:	00f707b3          	add	a5,a4,a5
 8f8:	d0f43423          	sd	a5,-760(s0)
 8fc:	f3043503          	ld	a0,-208(s0)
 900:	f04ff0ef          	jal	4 <atoi>
 904:	00050793          	mv	a5,a0
 908:	f0f42e23          	sw	a5,-228(s0)
 90c:	00300593          	li	a1,3
 910:	f4043503          	ld	a0,-192(s0)
 914:	3cc010ef          	jal	1ce0 <open>
 918:	00050793          	mv	a5,a0
 91c:	f0f42c23          	sw	a5,-232(s0)
 920:	f1c42703          	lw	a4,-228(s0)
 924:	f1842783          	lw	a5,-232(s0)
 928:	00000613          	li	a2,0
 92c:	00070593          	mv	a1,a4
 930:	00078513          	mv	a0,a5
 934:	440010ef          	jal	1d74 <lseek>
 938:	f5442703          	lw	a4,-172(s0)
 93c:	f1842783          	lw	a5,-232(s0)
 940:	00070613          	mv	a2,a4
 944:	f2043583          	ld	a1,-224(s0)
 948:	00078513          	mv	a0,a5
 94c:	1a0010ef          	jal	1aec <write>
 950:	f1842783          	lw	a5,-232(s0)
 954:	00078513          	mv	a0,a5
 958:	3d0010ef          	jal	1d28 <close>
 95c:	00048113          	mv	sp,s1
 960:	0140006f          	j	974 <parse_cmd+0x730>
 964:	d0843583          	ld	a1,-760(s0)
 968:	00001517          	auipc	a0,0x1
 96c:	4b050513          	addi	a0,a0,1200 # 1e18 <lseek+0xa4>
 970:	030010ef          	jal	19a0 <printf>
 974:	c9040113          	addi	sp,s0,-880
 978:	36813083          	ld	ra,872(sp)
 97c:	36013403          	ld	s0,864(sp)
 980:	35813483          	ld	s1,856(sp)
 984:	35013903          	ld	s2,848(sp)
 988:	34813983          	ld	s3,840(sp)
 98c:	34013a03          	ld	s4,832(sp)
 990:	33813a83          	ld	s5,824(sp)
 994:	33013b03          	ld	s6,816(sp)
 998:	32813b83          	ld	s7,808(sp)
 99c:	32013c03          	ld	s8,800(sp)
 9a0:	31813c83          	ld	s9,792(sp)
 9a4:	31013d03          	ld	s10,784(sp)
 9a8:	30813d83          	ld	s11,776(sp)
 9ac:	37010113          	addi	sp,sp,880
 9b0:	00008067          	ret

Disassembly of section .text.main:

00000000000009b4 <main>:
 9b4:	f6010113          	addi	sp,sp,-160
 9b8:	08113c23          	sd	ra,152(sp)
 9bc:	08813823          	sd	s0,144(sp)
 9c0:	0a010413          	addi	s0,sp,160
 9c4:	00f00613          	li	a2,15
 9c8:	00001597          	auipc	a1,0x1
 9cc:	46858593          	addi	a1,a1,1128 # 1e30 <lseek+0xbc>
 9d0:	00100513          	li	a0,1
 9d4:	118010ef          	jal	1aec <write>
 9d8:	00f00613          	li	a2,15
 9dc:	00001597          	auipc	a1,0x1
 9e0:	46458593          	addi	a1,a1,1124 # 1e40 <lseek+0xcc>
 9e4:	00200513          	li	a0,2
 9e8:	104010ef          	jal	1aec <write>
 9ec:	fe042623          	sw	zero,-20(s0)
 9f0:	00001517          	auipc	a0,0x1
 9f4:	46050513          	addi	a0,a0,1120 # 1e50 <lseek+0xdc>
 9f8:	7a9000ef          	jal	19a0 <printf>
 9fc:	fe840793          	addi	a5,s0,-24
 a00:	00100613          	li	a2,1
 a04:	00078593          	mv	a1,a5
 a08:	00000513          	li	a0,0
 a0c:	204010ef          	jal	1c10 <read>
 a10:	fe844783          	lbu	a5,-24(s0)
 a14:	00078713          	mv	a4,a5
 a18:	00d00793          	li	a5,13
 a1c:	00f70a63          	beq	a4,a5,a30 <main+0x7c>
 a20:	fe844783          	lbu	a5,-24(s0)
 a24:	00078713          	mv	a4,a5
 a28:	00a00793          	li	a5,10
 a2c:	04f71863          	bne	a4,a5,a7c <main+0xc8>
 a30:	00100613          	li	a2,1
 a34:	00001597          	auipc	a1,0x1
 a38:	3b458593          	addi	a1,a1,948 # 1de8 <lseek+0x74>
 a3c:	00100513          	li	a0,1
 a40:	0ac010ef          	jal	1aec <write>
 a44:	fec42783          	lw	a5,-20(s0)
 a48:	ff078793          	addi	a5,a5,-16
 a4c:	008787b3          	add	a5,a5,s0
 a50:	f6078c23          	sb	zero,-136(a5)
 a54:	fec42703          	lw	a4,-20(s0)
 a58:	f6840793          	addi	a5,s0,-152
 a5c:	00070593          	mv	a1,a4
 a60:	00078513          	mv	a0,a5
 a64:	fe0ff0ef          	jal	244 <parse_cmd>
 a68:	fe042623          	sw	zero,-20(s0)
 a6c:	00001517          	auipc	a0,0x1
 a70:	3e450513          	addi	a0,a0,996 # 1e50 <lseek+0xdc>
 a74:	72d000ef          	jal	19a0 <printf>
 a78:	0740006f          	j	aec <main+0x138>
 a7c:	fe844783          	lbu	a5,-24(s0)
 a80:	00078713          	mv	a4,a5
 a84:	07f00793          	li	a5,127
 a88:	02f71a63          	bne	a4,a5,abc <main+0x108>
 a8c:	fec42783          	lw	a5,-20(s0)
 a90:	0007879b          	sext.w	a5,a5
 a94:	f6f054e3          	blez	a5,9fc <main+0x48>
 a98:	00300613          	li	a2,3
 a9c:	00001597          	auipc	a1,0x1
 aa0:	3cc58593          	addi	a1,a1,972 # 1e68 <lseek+0xf4>
 aa4:	00100513          	li	a0,1
 aa8:	044010ef          	jal	1aec <write>
 aac:	fec42783          	lw	a5,-20(s0)
 ab0:	fff7879b          	addiw	a5,a5,-1
 ab4:	fef42623          	sw	a5,-20(s0)
 ab8:	f45ff06f          	j	9fc <main+0x48>
 abc:	fe840793          	addi	a5,s0,-24
 ac0:	00100613          	li	a2,1
 ac4:	00078593          	mv	a1,a5
 ac8:	00100513          	li	a0,1
 acc:	020010ef          	jal	1aec <write>
 ad0:	fec42783          	lw	a5,-20(s0)
 ad4:	0017871b          	addiw	a4,a5,1
 ad8:	fee42623          	sw	a4,-20(s0)
 adc:	fe844703          	lbu	a4,-24(s0)
 ae0:	ff078793          	addi	a5,a5,-16
 ae4:	008787b3          	add	a5,a5,s0
 ae8:	f6e78c23          	sb	a4,-136(a5)
 aec:	f11ff06f          	j	9fc <main+0x48>

Disassembly of section .text.putc:

0000000000000af0 <putc>:
 af0:	fe010113          	addi	sp,sp,-32
 af4:	00813c23          	sd	s0,24(sp)
 af8:	02010413          	addi	s0,sp,32
 afc:	00050793          	mv	a5,a0
 b00:	fef42623          	sw	a5,-20(s0)
 b04:	00002797          	auipc	a5,0x2
 b08:	6e478793          	addi	a5,a5,1764 # 31e8 <tail>
 b0c:	0007a783          	lw	a5,0(a5)
 b10:	0017871b          	addiw	a4,a5,1
 b14:	0007069b          	sext.w	a3,a4
 b18:	00002717          	auipc	a4,0x2
 b1c:	6d070713          	addi	a4,a4,1744 # 31e8 <tail>
 b20:	00d72023          	sw	a3,0(a4)
 b24:	fec42703          	lw	a4,-20(s0)
 b28:	0ff77713          	zext.b	a4,a4
 b2c:	00002697          	auipc	a3,0x2
 b30:	6c468693          	addi	a3,a3,1732 # 31f0 <buffer>
 b34:	00f687b3          	add	a5,a3,a5
 b38:	00e78023          	sb	a4,0(a5)
 b3c:	fec42783          	lw	a5,-20(s0)
 b40:	0ff7f793          	zext.b	a5,a5
 b44:	0007879b          	sext.w	a5,a5
 b48:	00078513          	mv	a0,a5
 b4c:	01813403          	ld	s0,24(sp)
 b50:	02010113          	addi	sp,sp,32
 b54:	00008067          	ret

Disassembly of section .text.isspace:

0000000000000b58 <isspace>:
 b58:	fe010113          	addi	sp,sp,-32
 b5c:	00813c23          	sd	s0,24(sp)
 b60:	02010413          	addi	s0,sp,32
 b64:	00050793          	mv	a5,a0
 b68:	fef42623          	sw	a5,-20(s0)
 b6c:	fec42783          	lw	a5,-20(s0)
 b70:	0007871b          	sext.w	a4,a5
 b74:	02000793          	li	a5,32
 b78:	02f70263          	beq	a4,a5,b9c <isspace+0x44>
 b7c:	fec42783          	lw	a5,-20(s0)
 b80:	0007871b          	sext.w	a4,a5
 b84:	00800793          	li	a5,8
 b88:	00e7de63          	bge	a5,a4,ba4 <isspace+0x4c>
 b8c:	fec42783          	lw	a5,-20(s0)
 b90:	0007871b          	sext.w	a4,a5
 b94:	00d00793          	li	a5,13
 b98:	00e7c663          	blt	a5,a4,ba4 <isspace+0x4c>
 b9c:	00100793          	li	a5,1
 ba0:	0080006f          	j	ba8 <isspace+0x50>
 ba4:	00000793          	li	a5,0
 ba8:	00078513          	mv	a0,a5
 bac:	01813403          	ld	s0,24(sp)
 bb0:	02010113          	addi	sp,sp,32
 bb4:	00008067          	ret

Disassembly of section .text.strtol:

0000000000000bb8 <strtol>:
 bb8:	fb010113          	addi	sp,sp,-80
 bbc:	04113423          	sd	ra,72(sp)
 bc0:	04813023          	sd	s0,64(sp)
 bc4:	05010413          	addi	s0,sp,80
 bc8:	fca43423          	sd	a0,-56(s0)
 bcc:	fcb43023          	sd	a1,-64(s0)
 bd0:	00060793          	mv	a5,a2
 bd4:	faf42e23          	sw	a5,-68(s0)
 bd8:	fe043423          	sd	zero,-24(s0)
 bdc:	fe042223          	sw	zero,-28(s0)
 be0:	fc843783          	ld	a5,-56(s0)
 be4:	fcf43c23          	sd	a5,-40(s0)
 be8:	0100006f          	j	bf8 <strtol+0x40>
 bec:	fd843783          	ld	a5,-40(s0)
 bf0:	00178793          	addi	a5,a5,1
 bf4:	fcf43c23          	sd	a5,-40(s0)
 bf8:	fd843783          	ld	a5,-40(s0)
 bfc:	0007c783          	lbu	a5,0(a5)
 c00:	0007879b          	sext.w	a5,a5
 c04:	00078513          	mv	a0,a5
 c08:	f51ff0ef          	jal	b58 <isspace>
 c0c:	00050793          	mv	a5,a0
 c10:	fc079ee3          	bnez	a5,bec <strtol+0x34>
 c14:	fd843783          	ld	a5,-40(s0)
 c18:	0007c783          	lbu	a5,0(a5)
 c1c:	00078713          	mv	a4,a5
 c20:	02d00793          	li	a5,45
 c24:	00f71e63          	bne	a4,a5,c40 <strtol+0x88>
 c28:	00100793          	li	a5,1
 c2c:	fef42223          	sw	a5,-28(s0)
 c30:	fd843783          	ld	a5,-40(s0)
 c34:	00178793          	addi	a5,a5,1
 c38:	fcf43c23          	sd	a5,-40(s0)
 c3c:	0240006f          	j	c60 <strtol+0xa8>
 c40:	fd843783          	ld	a5,-40(s0)
 c44:	0007c783          	lbu	a5,0(a5)
 c48:	00078713          	mv	a4,a5
 c4c:	02b00793          	li	a5,43
 c50:	00f71863          	bne	a4,a5,c60 <strtol+0xa8>
 c54:	fd843783          	ld	a5,-40(s0)
 c58:	00178793          	addi	a5,a5,1
 c5c:	fcf43c23          	sd	a5,-40(s0)
 c60:	fbc42783          	lw	a5,-68(s0)
 c64:	0007879b          	sext.w	a5,a5
 c68:	06079c63          	bnez	a5,ce0 <strtol+0x128>
 c6c:	fd843783          	ld	a5,-40(s0)
 c70:	0007c783          	lbu	a5,0(a5)
 c74:	00078713          	mv	a4,a5
 c78:	03000793          	li	a5,48
 c7c:	04f71e63          	bne	a4,a5,cd8 <strtol+0x120>
 c80:	fd843783          	ld	a5,-40(s0)
 c84:	00178793          	addi	a5,a5,1
 c88:	fcf43c23          	sd	a5,-40(s0)
 c8c:	fd843783          	ld	a5,-40(s0)
 c90:	0007c783          	lbu	a5,0(a5)
 c94:	00078713          	mv	a4,a5
 c98:	07800793          	li	a5,120
 c9c:	00f70c63          	beq	a4,a5,cb4 <strtol+0xfc>
 ca0:	fd843783          	ld	a5,-40(s0)
 ca4:	0007c783          	lbu	a5,0(a5)
 ca8:	00078713          	mv	a4,a5
 cac:	05800793          	li	a5,88
 cb0:	00f71e63          	bne	a4,a5,ccc <strtol+0x114>
 cb4:	01000793          	li	a5,16
 cb8:	faf42e23          	sw	a5,-68(s0)
 cbc:	fd843783          	ld	a5,-40(s0)
 cc0:	00178793          	addi	a5,a5,1
 cc4:	fcf43c23          	sd	a5,-40(s0)
 cc8:	0180006f          	j	ce0 <strtol+0x128>
 ccc:	00800793          	li	a5,8
 cd0:	faf42e23          	sw	a5,-68(s0)
 cd4:	00c0006f          	j	ce0 <strtol+0x128>
 cd8:	00a00793          	li	a5,10
 cdc:	faf42e23          	sw	a5,-68(s0)
 ce0:	fd843783          	ld	a5,-40(s0)
 ce4:	0007c783          	lbu	a5,0(a5)
 ce8:	00078713          	mv	a4,a5
 cec:	02f00793          	li	a5,47
 cf0:	02e7f863          	bgeu	a5,a4,d20 <strtol+0x168>
 cf4:	fd843783          	ld	a5,-40(s0)
 cf8:	0007c783          	lbu	a5,0(a5)
 cfc:	00078713          	mv	a4,a5
 d00:	03900793          	li	a5,57
 d04:	00e7ee63          	bltu	a5,a4,d20 <strtol+0x168>
 d08:	fd843783          	ld	a5,-40(s0)
 d0c:	0007c783          	lbu	a5,0(a5)
 d10:	0007879b          	sext.w	a5,a5
 d14:	fd07879b          	addiw	a5,a5,-48
 d18:	fcf42a23          	sw	a5,-44(s0)
 d1c:	0800006f          	j	d9c <strtol+0x1e4>
 d20:	fd843783          	ld	a5,-40(s0)
 d24:	0007c783          	lbu	a5,0(a5)
 d28:	00078713          	mv	a4,a5
 d2c:	06000793          	li	a5,96
 d30:	02e7f863          	bgeu	a5,a4,d60 <strtol+0x1a8>
 d34:	fd843783          	ld	a5,-40(s0)
 d38:	0007c783          	lbu	a5,0(a5)
 d3c:	00078713          	mv	a4,a5
 d40:	07a00793          	li	a5,122
 d44:	00e7ee63          	bltu	a5,a4,d60 <strtol+0x1a8>
 d48:	fd843783          	ld	a5,-40(s0)
 d4c:	0007c783          	lbu	a5,0(a5)
 d50:	0007879b          	sext.w	a5,a5
 d54:	fa97879b          	addiw	a5,a5,-87
 d58:	fcf42a23          	sw	a5,-44(s0)
 d5c:	0400006f          	j	d9c <strtol+0x1e4>
 d60:	fd843783          	ld	a5,-40(s0)
 d64:	0007c783          	lbu	a5,0(a5)
 d68:	00078713          	mv	a4,a5
 d6c:	04000793          	li	a5,64
 d70:	06e7f863          	bgeu	a5,a4,de0 <strtol+0x228>
 d74:	fd843783          	ld	a5,-40(s0)
 d78:	0007c783          	lbu	a5,0(a5)
 d7c:	00078713          	mv	a4,a5
 d80:	05a00793          	li	a5,90
 d84:	04e7ee63          	bltu	a5,a4,de0 <strtol+0x228>
 d88:	fd843783          	ld	a5,-40(s0)
 d8c:	0007c783          	lbu	a5,0(a5)
 d90:	0007879b          	sext.w	a5,a5
 d94:	fc97879b          	addiw	a5,a5,-55
 d98:	fcf42a23          	sw	a5,-44(s0)
 d9c:	fd442783          	lw	a5,-44(s0)
 da0:	00078713          	mv	a4,a5
 da4:	fbc42783          	lw	a5,-68(s0)
 da8:	0007071b          	sext.w	a4,a4
 dac:	0007879b          	sext.w	a5,a5
 db0:	02f75663          	bge	a4,a5,ddc <strtol+0x224>
 db4:	fbc42703          	lw	a4,-68(s0)
 db8:	fe843783          	ld	a5,-24(s0)
 dbc:	02f70733          	mul	a4,a4,a5
 dc0:	fd442783          	lw	a5,-44(s0)
 dc4:	00f707b3          	add	a5,a4,a5
 dc8:	fef43423          	sd	a5,-24(s0)
 dcc:	fd843783          	ld	a5,-40(s0)
 dd0:	00178793          	addi	a5,a5,1
 dd4:	fcf43c23          	sd	a5,-40(s0)
 dd8:	f09ff06f          	j	ce0 <strtol+0x128>
 ddc:	00000013          	nop
 de0:	fc043783          	ld	a5,-64(s0)
 de4:	00078863          	beqz	a5,df4 <strtol+0x23c>
 de8:	fc043783          	ld	a5,-64(s0)
 dec:	fd843703          	ld	a4,-40(s0)
 df0:	00e7b023          	sd	a4,0(a5)
 df4:	fe442783          	lw	a5,-28(s0)
 df8:	0007879b          	sext.w	a5,a5
 dfc:	00078863          	beqz	a5,e0c <strtol+0x254>
 e00:	fe843783          	ld	a5,-24(s0)
 e04:	40f007b3          	neg	a5,a5
 e08:	0080006f          	j	e10 <strtol+0x258>
 e0c:	fe843783          	ld	a5,-24(s0)
 e10:	00078513          	mv	a0,a5
 e14:	04813083          	ld	ra,72(sp)
 e18:	04013403          	ld	s0,64(sp)
 e1c:	05010113          	addi	sp,sp,80
 e20:	00008067          	ret

Disassembly of section .text.puts_wo_nl:

0000000000000e24 <puts_wo_nl>:
 e24:	fd010113          	addi	sp,sp,-48
 e28:	02113423          	sd	ra,40(sp)
 e2c:	02813023          	sd	s0,32(sp)
 e30:	03010413          	addi	s0,sp,48
 e34:	fca43c23          	sd	a0,-40(s0)
 e38:	fcb43823          	sd	a1,-48(s0)
 e3c:	fd043783          	ld	a5,-48(s0)
 e40:	00079863          	bnez	a5,e50 <puts_wo_nl+0x2c>
 e44:	00001797          	auipc	a5,0x1
 e48:	02c78793          	addi	a5,a5,44 # 1e70 <lseek+0xfc>
 e4c:	fcf43823          	sd	a5,-48(s0)
 e50:	fd043783          	ld	a5,-48(s0)
 e54:	fef43423          	sd	a5,-24(s0)
 e58:	0240006f          	j	e7c <puts_wo_nl+0x58>
 e5c:	fe843783          	ld	a5,-24(s0)
 e60:	00178713          	addi	a4,a5,1
 e64:	fee43423          	sd	a4,-24(s0)
 e68:	0007c783          	lbu	a5,0(a5)
 e6c:	0007871b          	sext.w	a4,a5
 e70:	fd843783          	ld	a5,-40(s0)
 e74:	00070513          	mv	a0,a4
 e78:	000780e7          	jalr	a5
 e7c:	fe843783          	ld	a5,-24(s0)
 e80:	0007c783          	lbu	a5,0(a5)
 e84:	fc079ce3          	bnez	a5,e5c <puts_wo_nl+0x38>
 e88:	fe843703          	ld	a4,-24(s0)
 e8c:	fd043783          	ld	a5,-48(s0)
 e90:	40f707b3          	sub	a5,a4,a5
 e94:	0007879b          	sext.w	a5,a5
 e98:	00078513          	mv	a0,a5
 e9c:	02813083          	ld	ra,40(sp)
 ea0:	02013403          	ld	s0,32(sp)
 ea4:	03010113          	addi	sp,sp,48
 ea8:	00008067          	ret

Disassembly of section .text.print_dec_int:

0000000000000eac <print_dec_int>:
     eac:	f9010113          	addi	sp,sp,-112
     eb0:	06113423          	sd	ra,104(sp)
     eb4:	06813023          	sd	s0,96(sp)
     eb8:	07010413          	addi	s0,sp,112
     ebc:	faa43423          	sd	a0,-88(s0)
     ec0:	fab43023          	sd	a1,-96(s0)
     ec4:	00060793          	mv	a5,a2
     ec8:	f8d43823          	sd	a3,-112(s0)
     ecc:	f8f42e23          	sw	a5,-100(s0)
     ed0:	f9c42783          	lw	a5,-100(s0)
     ed4:	0007879b          	sext.w	a5,a5
     ed8:	02078663          	beqz	a5,f04 <print_dec_int+0x58>
     edc:	fa043703          	ld	a4,-96(s0)
     ee0:	fff00793          	li	a5,-1
     ee4:	03f79793          	slli	a5,a5,0x3f
     ee8:	00f71e63          	bne	a4,a5,f04 <print_dec_int+0x58>
     eec:	00001597          	auipc	a1,0x1
     ef0:	f8c58593          	addi	a1,a1,-116 # 1e78 <lseek+0x104>
     ef4:	fa843503          	ld	a0,-88(s0)
     ef8:	f2dff0ef          	jal	e24 <puts_wo_nl>
     efc:	00050793          	mv	a5,a0
     f00:	2940006f          	j	1194 <print_dec_int+0x2e8>
     f04:	f9043783          	ld	a5,-112(s0)
     f08:	01c7a783          	lw	a5,28(a5)
     f0c:	00079a63          	bnez	a5,f20 <print_dec_int+0x74>
     f10:	fa043783          	ld	a5,-96(s0)
     f14:	00079663          	bnez	a5,f20 <print_dec_int+0x74>
     f18:	00000793          	li	a5,0
     f1c:	2780006f          	j	1194 <print_dec_int+0x2e8>
     f20:	fe042623          	sw	zero,-20(s0)
     f24:	f9c42783          	lw	a5,-100(s0)
     f28:	0007879b          	sext.w	a5,a5
     f2c:	02078063          	beqz	a5,f4c <print_dec_int+0xa0>
     f30:	fa043783          	ld	a5,-96(s0)
     f34:	0007dc63          	bgez	a5,f4c <print_dec_int+0xa0>
     f38:	00100793          	li	a5,1
     f3c:	fef42623          	sw	a5,-20(s0)
     f40:	fa043783          	ld	a5,-96(s0)
     f44:	40f007b3          	neg	a5,a5
     f48:	faf43023          	sd	a5,-96(s0)
     f4c:	fe042423          	sw	zero,-24(s0)
     f50:	f9c42783          	lw	a5,-100(s0)
     f54:	0007879b          	sext.w	a5,a5
     f58:	02078863          	beqz	a5,f88 <print_dec_int+0xdc>
     f5c:	fec42783          	lw	a5,-20(s0)
     f60:	0007879b          	sext.w	a5,a5
     f64:	00079e63          	bnez	a5,f80 <print_dec_int+0xd4>
     f68:	f9043783          	ld	a5,-112(s0)
     f6c:	0147a783          	lw	a5,20(a5)
     f70:	00079863          	bnez	a5,f80 <print_dec_int+0xd4>
     f74:	f9043783          	ld	a5,-112(s0)
     f78:	0107a783          	lw	a5,16(a5)
     f7c:	00078663          	beqz	a5,f88 <print_dec_int+0xdc>
     f80:	00100793          	li	a5,1
     f84:	0080006f          	j	f8c <print_dec_int+0xe0>
     f88:	00000793          	li	a5,0
     f8c:	fcf42a23          	sw	a5,-44(s0)
     f90:	fa043703          	ld	a4,-96(s0)
     f94:	00a00793          	li	a5,10
     f98:	02f777b3          	remu	a5,a4,a5
     f9c:	0ff7f713          	zext.b	a4,a5
     fa0:	fe842783          	lw	a5,-24(s0)
     fa4:	0017869b          	addiw	a3,a5,1
     fa8:	fed42423          	sw	a3,-24(s0)
     fac:	0307071b          	addiw	a4,a4,48
     fb0:	0ff77713          	zext.b	a4,a4
     fb4:	ff078793          	addi	a5,a5,-16
     fb8:	008787b3          	add	a5,a5,s0
     fbc:	fce78423          	sb	a4,-56(a5)
     fc0:	fa043703          	ld	a4,-96(s0)
     fc4:	00a00793          	li	a5,10
     fc8:	02f757b3          	divu	a5,a4,a5
     fcc:	faf43023          	sd	a5,-96(s0)
     fd0:	fa043783          	ld	a5,-96(s0)
     fd4:	fa079ee3          	bnez	a5,f90 <print_dec_int+0xe4>
     fd8:	f9043783          	ld	a5,-112(s0)
     fdc:	01c7a783          	lw	a5,28(a5)
     fe0:	00078713          	mv	a4,a5
     fe4:	fff00793          	li	a5,-1
     fe8:	02f71063          	bne	a4,a5,1008 <print_dec_int+0x15c>
     fec:	f9043783          	ld	a5,-112(s0)
     ff0:	00c7a783          	lw	a5,12(a5)
     ff4:	00078a63          	beqz	a5,1008 <print_dec_int+0x15c>
     ff8:	f9043783          	ld	a5,-112(s0)
     ffc:	0187a703          	lw	a4,24(a5)
    1000:	f9043783          	ld	a5,-112(s0)
    1004:	00e7ae23          	sw	a4,28(a5)
    1008:	fe042223          	sw	zero,-28(s0)
    100c:	f9043783          	ld	a5,-112(s0)
    1010:	0187a703          	lw	a4,24(a5)
    1014:	fe842783          	lw	a5,-24(s0)
    1018:	fcf42823          	sw	a5,-48(s0)
    101c:	f9043783          	ld	a5,-112(s0)
    1020:	01c7a783          	lw	a5,28(a5)
    1024:	fcf42623          	sw	a5,-52(s0)
    1028:	fd042783          	lw	a5,-48(s0)
    102c:	00078593          	mv	a1,a5
    1030:	fcc42783          	lw	a5,-52(s0)
    1034:	00078613          	mv	a2,a5
    1038:	0006069b          	sext.w	a3,a2
    103c:	0005879b          	sext.w	a5,a1
    1040:	00f6d463          	bge	a3,a5,1048 <print_dec_int+0x19c>
    1044:	00058613          	mv	a2,a1
    1048:	0006079b          	sext.w	a5,a2
    104c:	40f707bb          	subw	a5,a4,a5
    1050:	0007879b          	sext.w	a5,a5
    1054:	0007879b          	sext.w	a5,a5
    1058:	fd442703          	lw	a4,-44(s0)
    105c:	40e787bb          	subw	a5,a5,a4
    1060:	0007879b          	sext.w	a5,a5
    1064:	fef42023          	sw	a5,-32(s0)
    1068:	0280006f          	j	1090 <print_dec_int+0x1e4>
    106c:	fa843783          	ld	a5,-88(s0)
    1070:	02000513          	li	a0,32
    1074:	000780e7          	jalr	a5
    1078:	fe442783          	lw	a5,-28(s0)
    107c:	0017879b          	addiw	a5,a5,1
    1080:	fef42223          	sw	a5,-28(s0)
    1084:	fe042783          	lw	a5,-32(s0)
    1088:	fff7879b          	addiw	a5,a5,-1
    108c:	fef42023          	sw	a5,-32(s0)
    1090:	fe042783          	lw	a5,-32(s0)
    1094:	0007879b          	sext.w	a5,a5
    1098:	fcf04ae3          	bgtz	a5,106c <print_dec_int+0x1c0>
    109c:	fd442783          	lw	a5,-44(s0)
    10a0:	0007879b          	sext.w	a5,a5
    10a4:	04078463          	beqz	a5,10ec <print_dec_int+0x240>
    10a8:	fec42783          	lw	a5,-20(s0)
    10ac:	0007879b          	sext.w	a5,a5
    10b0:	02079063          	bnez	a5,10d0 <print_dec_int+0x224>
    10b4:	f9043783          	ld	a5,-112(s0)
    10b8:	0147a783          	lw	a5,20(a5)
    10bc:	00078663          	beqz	a5,10c8 <print_dec_int+0x21c>
    10c0:	02b00793          	li	a5,43
    10c4:	0100006f          	j	10d4 <print_dec_int+0x228>
    10c8:	02000793          	li	a5,32
    10cc:	0080006f          	j	10d4 <print_dec_int+0x228>
    10d0:	02d00793          	li	a5,45
    10d4:	fa843703          	ld	a4,-88(s0)
    10d8:	00078513          	mv	a0,a5
    10dc:	000700e7          	jalr	a4
    10e0:	fe442783          	lw	a5,-28(s0)
    10e4:	0017879b          	addiw	a5,a5,1
    10e8:	fef42223          	sw	a5,-28(s0)
    10ec:	fe842783          	lw	a5,-24(s0)
    10f0:	fcf42e23          	sw	a5,-36(s0)
    10f4:	0280006f          	j	111c <print_dec_int+0x270>
    10f8:	fa843783          	ld	a5,-88(s0)
    10fc:	03000513          	li	a0,48
    1100:	000780e7          	jalr	a5
    1104:	fe442783          	lw	a5,-28(s0)
    1108:	0017879b          	addiw	a5,a5,1
    110c:	fef42223          	sw	a5,-28(s0)
    1110:	fdc42783          	lw	a5,-36(s0)
    1114:	0017879b          	addiw	a5,a5,1
    1118:	fcf42e23          	sw	a5,-36(s0)
    111c:	f9043783          	ld	a5,-112(s0)
    1120:	01c7a783          	lw	a5,28(a5)
    1124:	0007879b          	sext.w	a5,a5
    1128:	fd442703          	lw	a4,-44(s0)
    112c:	40e787bb          	subw	a5,a5,a4
    1130:	0007871b          	sext.w	a4,a5
    1134:	fdc42783          	lw	a5,-36(s0)
    1138:	fce7e0e3          	bltu	a5,a4,10f8 <print_dec_int+0x24c>
    113c:	fe842783          	lw	a5,-24(s0)
    1140:	fff7879b          	addiw	a5,a5,-1
    1144:	fcf42c23          	sw	a5,-40(s0)
    1148:	03c0006f          	j	1184 <print_dec_int+0x2d8>
    114c:	fd842783          	lw	a5,-40(s0)
    1150:	ff078793          	addi	a5,a5,-16
    1154:	008787b3          	add	a5,a5,s0
    1158:	fc87c783          	lbu	a5,-56(a5)
    115c:	0007871b          	sext.w	a4,a5
    1160:	fa843783          	ld	a5,-88(s0)
    1164:	00070513          	mv	a0,a4
    1168:	000780e7          	jalr	a5
    116c:	fe442783          	lw	a5,-28(s0)
    1170:	0017879b          	addiw	a5,a5,1
    1174:	fef42223          	sw	a5,-28(s0)
    1178:	fd842783          	lw	a5,-40(s0)
    117c:	fff7879b          	addiw	a5,a5,-1
    1180:	fcf42c23          	sw	a5,-40(s0)
    1184:	fd842783          	lw	a5,-40(s0)
    1188:	0007879b          	sext.w	a5,a5
    118c:	fc07d0e3          	bgez	a5,114c <print_dec_int+0x2a0>
    1190:	fe442783          	lw	a5,-28(s0)
    1194:	00078513          	mv	a0,a5
    1198:	06813083          	ld	ra,104(sp)
    119c:	06013403          	ld	s0,96(sp)
    11a0:	07010113          	addi	sp,sp,112
    11a4:	00008067          	ret

Disassembly of section .text.vprintfmt:

00000000000011a8 <vprintfmt>:
    11a8:	f2010113          	addi	sp,sp,-224
    11ac:	0c113c23          	sd	ra,216(sp)
    11b0:	0c813823          	sd	s0,208(sp)
    11b4:	0e010413          	addi	s0,sp,224
    11b8:	f2a43c23          	sd	a0,-200(s0)
    11bc:	f2b43823          	sd	a1,-208(s0)
    11c0:	f2c43423          	sd	a2,-216(s0)
    11c4:	f6043823          	sd	zero,-144(s0)
    11c8:	f6043c23          	sd	zero,-136(s0)
    11cc:	f8043023          	sd	zero,-128(s0)
    11d0:	f8043423          	sd	zero,-120(s0)
    11d4:	fe042623          	sw	zero,-20(s0)
    11d8:	7a40006f          	j	197c <vprintfmt+0x7d4>
    11dc:	f7042783          	lw	a5,-144(s0)
    11e0:	72078a63          	beqz	a5,1914 <vprintfmt+0x76c>
    11e4:	f3043783          	ld	a5,-208(s0)
    11e8:	0007c783          	lbu	a5,0(a5)
    11ec:	00078713          	mv	a4,a5
    11f0:	02300793          	li	a5,35
    11f4:	00f71863          	bne	a4,a5,1204 <vprintfmt+0x5c>
    11f8:	00100793          	li	a5,1
    11fc:	f6f42c23          	sw	a5,-136(s0)
    1200:	7700006f          	j	1970 <vprintfmt+0x7c8>
    1204:	f3043783          	ld	a5,-208(s0)
    1208:	0007c783          	lbu	a5,0(a5)
    120c:	00078713          	mv	a4,a5
    1210:	03000793          	li	a5,48
    1214:	00f71863          	bne	a4,a5,1224 <vprintfmt+0x7c>
    1218:	00100793          	li	a5,1
    121c:	f6f42e23          	sw	a5,-132(s0)
    1220:	7500006f          	j	1970 <vprintfmt+0x7c8>
    1224:	f3043783          	ld	a5,-208(s0)
    1228:	0007c783          	lbu	a5,0(a5)
    122c:	00078713          	mv	a4,a5
    1230:	06c00793          	li	a5,108
    1234:	04f70063          	beq	a4,a5,1274 <vprintfmt+0xcc>
    1238:	f3043783          	ld	a5,-208(s0)
    123c:	0007c783          	lbu	a5,0(a5)
    1240:	00078713          	mv	a4,a5
    1244:	07a00793          	li	a5,122
    1248:	02f70663          	beq	a4,a5,1274 <vprintfmt+0xcc>
    124c:	f3043783          	ld	a5,-208(s0)
    1250:	0007c783          	lbu	a5,0(a5)
    1254:	00078713          	mv	a4,a5
    1258:	07400793          	li	a5,116
    125c:	00f70c63          	beq	a4,a5,1274 <vprintfmt+0xcc>
    1260:	f3043783          	ld	a5,-208(s0)
    1264:	0007c783          	lbu	a5,0(a5)
    1268:	00078713          	mv	a4,a5
    126c:	06a00793          	li	a5,106
    1270:	00f71863          	bne	a4,a5,1280 <vprintfmt+0xd8>
    1274:	00100793          	li	a5,1
    1278:	f6f42a23          	sw	a5,-140(s0)
    127c:	6f40006f          	j	1970 <vprintfmt+0x7c8>
    1280:	f3043783          	ld	a5,-208(s0)
    1284:	0007c783          	lbu	a5,0(a5)
    1288:	00078713          	mv	a4,a5
    128c:	02b00793          	li	a5,43
    1290:	00f71863          	bne	a4,a5,12a0 <vprintfmt+0xf8>
    1294:	00100793          	li	a5,1
    1298:	f8f42223          	sw	a5,-124(s0)
    129c:	6d40006f          	j	1970 <vprintfmt+0x7c8>
    12a0:	f3043783          	ld	a5,-208(s0)
    12a4:	0007c783          	lbu	a5,0(a5)
    12a8:	00078713          	mv	a4,a5
    12ac:	02000793          	li	a5,32
    12b0:	00f71863          	bne	a4,a5,12c0 <vprintfmt+0x118>
    12b4:	00100793          	li	a5,1
    12b8:	f8f42023          	sw	a5,-128(s0)
    12bc:	6b40006f          	j	1970 <vprintfmt+0x7c8>
    12c0:	f3043783          	ld	a5,-208(s0)
    12c4:	0007c783          	lbu	a5,0(a5)
    12c8:	00078713          	mv	a4,a5
    12cc:	02a00793          	li	a5,42
    12d0:	00f71e63          	bne	a4,a5,12ec <vprintfmt+0x144>
    12d4:	f2843783          	ld	a5,-216(s0)
    12d8:	00878713          	addi	a4,a5,8
    12dc:	f2e43423          	sd	a4,-216(s0)
    12e0:	0007a783          	lw	a5,0(a5)
    12e4:	f8f42423          	sw	a5,-120(s0)
    12e8:	6880006f          	j	1970 <vprintfmt+0x7c8>
    12ec:	f3043783          	ld	a5,-208(s0)
    12f0:	0007c783          	lbu	a5,0(a5)
    12f4:	00078713          	mv	a4,a5
    12f8:	03000793          	li	a5,48
    12fc:	04e7f663          	bgeu	a5,a4,1348 <vprintfmt+0x1a0>
    1300:	f3043783          	ld	a5,-208(s0)
    1304:	0007c783          	lbu	a5,0(a5)
    1308:	00078713          	mv	a4,a5
    130c:	03900793          	li	a5,57
    1310:	02e7ec63          	bltu	a5,a4,1348 <vprintfmt+0x1a0>
    1314:	f3043783          	ld	a5,-208(s0)
    1318:	f3040713          	addi	a4,s0,-208
    131c:	00a00613          	li	a2,10
    1320:	00070593          	mv	a1,a4
    1324:	00078513          	mv	a0,a5
    1328:	891ff0ef          	jal	bb8 <strtol>
    132c:	00050793          	mv	a5,a0
    1330:	0007879b          	sext.w	a5,a5
    1334:	f8f42423          	sw	a5,-120(s0)
    1338:	f3043783          	ld	a5,-208(s0)
    133c:	fff78793          	addi	a5,a5,-1
    1340:	f2f43823          	sd	a5,-208(s0)
    1344:	62c0006f          	j	1970 <vprintfmt+0x7c8>
    1348:	f3043783          	ld	a5,-208(s0)
    134c:	0007c783          	lbu	a5,0(a5)
    1350:	00078713          	mv	a4,a5
    1354:	02e00793          	li	a5,46
    1358:	06f71863          	bne	a4,a5,13c8 <vprintfmt+0x220>
    135c:	f3043783          	ld	a5,-208(s0)
    1360:	00178793          	addi	a5,a5,1
    1364:	f2f43823          	sd	a5,-208(s0)
    1368:	f3043783          	ld	a5,-208(s0)
    136c:	0007c783          	lbu	a5,0(a5)
    1370:	00078713          	mv	a4,a5
    1374:	02a00793          	li	a5,42
    1378:	00f71e63          	bne	a4,a5,1394 <vprintfmt+0x1ec>
    137c:	f2843783          	ld	a5,-216(s0)
    1380:	00878713          	addi	a4,a5,8
    1384:	f2e43423          	sd	a4,-216(s0)
    1388:	0007a783          	lw	a5,0(a5)
    138c:	f8f42623          	sw	a5,-116(s0)
    1390:	5e00006f          	j	1970 <vprintfmt+0x7c8>
    1394:	f3043783          	ld	a5,-208(s0)
    1398:	f3040713          	addi	a4,s0,-208
    139c:	00a00613          	li	a2,10
    13a0:	00070593          	mv	a1,a4
    13a4:	00078513          	mv	a0,a5
    13a8:	811ff0ef          	jal	bb8 <strtol>
    13ac:	00050793          	mv	a5,a0
    13b0:	0007879b          	sext.w	a5,a5
    13b4:	f8f42623          	sw	a5,-116(s0)
    13b8:	f3043783          	ld	a5,-208(s0)
    13bc:	fff78793          	addi	a5,a5,-1
    13c0:	f2f43823          	sd	a5,-208(s0)
    13c4:	5ac0006f          	j	1970 <vprintfmt+0x7c8>
    13c8:	f3043783          	ld	a5,-208(s0)
    13cc:	0007c783          	lbu	a5,0(a5)
    13d0:	00078713          	mv	a4,a5
    13d4:	07800793          	li	a5,120
    13d8:	02f70663          	beq	a4,a5,1404 <vprintfmt+0x25c>
    13dc:	f3043783          	ld	a5,-208(s0)
    13e0:	0007c783          	lbu	a5,0(a5)
    13e4:	00078713          	mv	a4,a5
    13e8:	05800793          	li	a5,88
    13ec:	00f70c63          	beq	a4,a5,1404 <vprintfmt+0x25c>
    13f0:	f3043783          	ld	a5,-208(s0)
    13f4:	0007c783          	lbu	a5,0(a5)
    13f8:	00078713          	mv	a4,a5
    13fc:	07000793          	li	a5,112
    1400:	2ef71c63          	bne	a4,a5,16f8 <vprintfmt+0x550>
    1404:	f3043783          	ld	a5,-208(s0)
    1408:	0007c783          	lbu	a5,0(a5)
    140c:	00078713          	mv	a4,a5
    1410:	07000793          	li	a5,112
    1414:	00f70663          	beq	a4,a5,1420 <vprintfmt+0x278>
    1418:	f7442783          	lw	a5,-140(s0)
    141c:	00078663          	beqz	a5,1428 <vprintfmt+0x280>
    1420:	00100793          	li	a5,1
    1424:	0080006f          	j	142c <vprintfmt+0x284>
    1428:	00000793          	li	a5,0
    142c:	faf42223          	sw	a5,-92(s0)
    1430:	fa442783          	lw	a5,-92(s0)
    1434:	0007879b          	sext.w	a5,a5
    1438:	00078c63          	beqz	a5,1450 <vprintfmt+0x2a8>
    143c:	f2843783          	ld	a5,-216(s0)
    1440:	00878713          	addi	a4,a5,8
    1444:	f2e43423          	sd	a4,-216(s0)
    1448:	0007b783          	ld	a5,0(a5)
    144c:	01c0006f          	j	1468 <vprintfmt+0x2c0>
    1450:	f2843783          	ld	a5,-216(s0)
    1454:	00878713          	addi	a4,a5,8
    1458:	f2e43423          	sd	a4,-216(s0)
    145c:	0007a783          	lw	a5,0(a5)
    1460:	02079793          	slli	a5,a5,0x20
    1464:	0207d793          	srli	a5,a5,0x20
    1468:	fef43023          	sd	a5,-32(s0)
    146c:	f8c42783          	lw	a5,-116(s0)
    1470:	02079463          	bnez	a5,1498 <vprintfmt+0x2f0>
    1474:	fe043783          	ld	a5,-32(s0)
    1478:	02079063          	bnez	a5,1498 <vprintfmt+0x2f0>
    147c:	f3043783          	ld	a5,-208(s0)
    1480:	0007c783          	lbu	a5,0(a5)
    1484:	00078713          	mv	a4,a5
    1488:	07000793          	li	a5,112
    148c:	00f70663          	beq	a4,a5,1498 <vprintfmt+0x2f0>
    1490:	f6042823          	sw	zero,-144(s0)
    1494:	4dc0006f          	j	1970 <vprintfmt+0x7c8>
    1498:	f3043783          	ld	a5,-208(s0)
    149c:	0007c783          	lbu	a5,0(a5)
    14a0:	00078713          	mv	a4,a5
    14a4:	07000793          	li	a5,112
    14a8:	00f70a63          	beq	a4,a5,14bc <vprintfmt+0x314>
    14ac:	f7842783          	lw	a5,-136(s0)
    14b0:	00078a63          	beqz	a5,14c4 <vprintfmt+0x31c>
    14b4:	fe043783          	ld	a5,-32(s0)
    14b8:	00078663          	beqz	a5,14c4 <vprintfmt+0x31c>
    14bc:	00100793          	li	a5,1
    14c0:	0080006f          	j	14c8 <vprintfmt+0x320>
    14c4:	00000793          	li	a5,0
    14c8:	faf42023          	sw	a5,-96(s0)
    14cc:	fc042e23          	sw	zero,-36(s0)
    14d0:	f3043783          	ld	a5,-208(s0)
    14d4:	0007c783          	lbu	a5,0(a5)
    14d8:	00078713          	mv	a4,a5
    14dc:	05800793          	li	a5,88
    14e0:	00f71863          	bne	a4,a5,14f0 <vprintfmt+0x348>
    14e4:	00001797          	auipc	a5,0x1
    14e8:	cd478793          	addi	a5,a5,-812 # 21b8 <upperxdigits.1>
    14ec:	00c0006f          	j	14f8 <vprintfmt+0x350>
    14f0:	00001797          	auipc	a5,0x1
    14f4:	ce078793          	addi	a5,a5,-800 # 21d0 <lowerxdigits.0>
    14f8:	f8f43c23          	sd	a5,-104(s0)
    14fc:	fe043783          	ld	a5,-32(s0)
    1500:	00f7f793          	andi	a5,a5,15
    1504:	f9843703          	ld	a4,-104(s0)
    1508:	00f70733          	add	a4,a4,a5
    150c:	fdc42783          	lw	a5,-36(s0)
    1510:	0017869b          	addiw	a3,a5,1
    1514:	fcd42e23          	sw	a3,-36(s0)
    1518:	00074703          	lbu	a4,0(a4)
    151c:	ff078793          	addi	a5,a5,-16
    1520:	008787b3          	add	a5,a5,s0
    1524:	f6e78823          	sb	a4,-144(a5)
    1528:	fe043783          	ld	a5,-32(s0)
    152c:	0047d793          	srli	a5,a5,0x4
    1530:	fef43023          	sd	a5,-32(s0)
    1534:	fe043783          	ld	a5,-32(s0)
    1538:	fc0792e3          	bnez	a5,14fc <vprintfmt+0x354>
    153c:	f8c42783          	lw	a5,-116(s0)
    1540:	00078713          	mv	a4,a5
    1544:	fff00793          	li	a5,-1
    1548:	02f71863          	bne	a4,a5,1578 <vprintfmt+0x3d0>
    154c:	f7c42783          	lw	a5,-132(s0)
    1550:	02078463          	beqz	a5,1578 <vprintfmt+0x3d0>
    1554:	f8842783          	lw	a5,-120(s0)
    1558:	0007871b          	sext.w	a4,a5
    155c:	fa042783          	lw	a5,-96(s0)
    1560:	0017979b          	slliw	a5,a5,0x1
    1564:	0007879b          	sext.w	a5,a5
    1568:	40f707bb          	subw	a5,a4,a5
    156c:	0007879b          	sext.w	a5,a5
    1570:	0007879b          	sext.w	a5,a5
    1574:	f8f42623          	sw	a5,-116(s0)
    1578:	f8842783          	lw	a5,-120(s0)
    157c:	0007871b          	sext.w	a4,a5
    1580:	fa042783          	lw	a5,-96(s0)
    1584:	0017979b          	slliw	a5,a5,0x1
    1588:	0007879b          	sext.w	a5,a5
    158c:	40f707bb          	subw	a5,a4,a5
    1590:	0007871b          	sext.w	a4,a5
    1594:	fdc42783          	lw	a5,-36(s0)
    1598:	f8f42a23          	sw	a5,-108(s0)
    159c:	f8c42783          	lw	a5,-116(s0)
    15a0:	f8f42823          	sw	a5,-112(s0)
    15a4:	f9442783          	lw	a5,-108(s0)
    15a8:	00078593          	mv	a1,a5
    15ac:	f9042783          	lw	a5,-112(s0)
    15b0:	00078613          	mv	a2,a5
    15b4:	0006069b          	sext.w	a3,a2
    15b8:	0005879b          	sext.w	a5,a1
    15bc:	00f6d463          	bge	a3,a5,15c4 <vprintfmt+0x41c>
    15c0:	00058613          	mv	a2,a1
    15c4:	0006079b          	sext.w	a5,a2
    15c8:	0007879b          	sext.w	a5,a5
    15cc:	40f707bb          	subw	a5,a4,a5
    15d0:	0007879b          	sext.w	a5,a5
    15d4:	fcf42c23          	sw	a5,-40(s0)
    15d8:	0280006f          	j	1600 <vprintfmt+0x458>
    15dc:	f3843783          	ld	a5,-200(s0)
    15e0:	02000513          	li	a0,32
    15e4:	000780e7          	jalr	a5
    15e8:	fec42783          	lw	a5,-20(s0)
    15ec:	0017879b          	addiw	a5,a5,1
    15f0:	fef42623          	sw	a5,-20(s0)
    15f4:	fd842783          	lw	a5,-40(s0)
    15f8:	fff7879b          	addiw	a5,a5,-1
    15fc:	fcf42c23          	sw	a5,-40(s0)
    1600:	fd842783          	lw	a5,-40(s0)
    1604:	0007879b          	sext.w	a5,a5
    1608:	fcf04ae3          	bgtz	a5,15dc <vprintfmt+0x434>
    160c:	fa042783          	lw	a5,-96(s0)
    1610:	0007879b          	sext.w	a5,a5
    1614:	04078463          	beqz	a5,165c <vprintfmt+0x4b4>
    1618:	f3843783          	ld	a5,-200(s0)
    161c:	03000513          	li	a0,48
    1620:	000780e7          	jalr	a5
    1624:	f3043783          	ld	a5,-208(s0)
    1628:	0007c783          	lbu	a5,0(a5)
    162c:	00078713          	mv	a4,a5
    1630:	05800793          	li	a5,88
    1634:	00f71663          	bne	a4,a5,1640 <vprintfmt+0x498>
    1638:	05800793          	li	a5,88
    163c:	0080006f          	j	1644 <vprintfmt+0x49c>
    1640:	07800793          	li	a5,120
    1644:	f3843703          	ld	a4,-200(s0)
    1648:	00078513          	mv	a0,a5
    164c:	000700e7          	jalr	a4
    1650:	fec42783          	lw	a5,-20(s0)
    1654:	0027879b          	addiw	a5,a5,2
    1658:	fef42623          	sw	a5,-20(s0)
    165c:	fdc42783          	lw	a5,-36(s0)
    1660:	fcf42a23          	sw	a5,-44(s0)
    1664:	0280006f          	j	168c <vprintfmt+0x4e4>
    1668:	f3843783          	ld	a5,-200(s0)
    166c:	03000513          	li	a0,48
    1670:	000780e7          	jalr	a5
    1674:	fec42783          	lw	a5,-20(s0)
    1678:	0017879b          	addiw	a5,a5,1
    167c:	fef42623          	sw	a5,-20(s0)
    1680:	fd442783          	lw	a5,-44(s0)
    1684:	0017879b          	addiw	a5,a5,1
    1688:	fcf42a23          	sw	a5,-44(s0)
    168c:	f8c42703          	lw	a4,-116(s0)
    1690:	fd442783          	lw	a5,-44(s0)
    1694:	0007879b          	sext.w	a5,a5
    1698:	fce7c8e3          	blt	a5,a4,1668 <vprintfmt+0x4c0>
    169c:	fdc42783          	lw	a5,-36(s0)
    16a0:	fff7879b          	addiw	a5,a5,-1
    16a4:	fcf42823          	sw	a5,-48(s0)
    16a8:	03c0006f          	j	16e4 <vprintfmt+0x53c>
    16ac:	fd042783          	lw	a5,-48(s0)
    16b0:	ff078793          	addi	a5,a5,-16
    16b4:	008787b3          	add	a5,a5,s0
    16b8:	f707c783          	lbu	a5,-144(a5)
    16bc:	0007871b          	sext.w	a4,a5
    16c0:	f3843783          	ld	a5,-200(s0)
    16c4:	00070513          	mv	a0,a4
    16c8:	000780e7          	jalr	a5
    16cc:	fec42783          	lw	a5,-20(s0)
    16d0:	0017879b          	addiw	a5,a5,1
    16d4:	fef42623          	sw	a5,-20(s0)
    16d8:	fd042783          	lw	a5,-48(s0)
    16dc:	fff7879b          	addiw	a5,a5,-1
    16e0:	fcf42823          	sw	a5,-48(s0)
    16e4:	fd042783          	lw	a5,-48(s0)
    16e8:	0007879b          	sext.w	a5,a5
    16ec:	fc07d0e3          	bgez	a5,16ac <vprintfmt+0x504>
    16f0:	f6042823          	sw	zero,-144(s0)
    16f4:	27c0006f          	j	1970 <vprintfmt+0x7c8>
    16f8:	f3043783          	ld	a5,-208(s0)
    16fc:	0007c783          	lbu	a5,0(a5)
    1700:	00078713          	mv	a4,a5
    1704:	06400793          	li	a5,100
    1708:	02f70663          	beq	a4,a5,1734 <vprintfmt+0x58c>
    170c:	f3043783          	ld	a5,-208(s0)
    1710:	0007c783          	lbu	a5,0(a5)
    1714:	00078713          	mv	a4,a5
    1718:	06900793          	li	a5,105
    171c:	00f70c63          	beq	a4,a5,1734 <vprintfmt+0x58c>
    1720:	f3043783          	ld	a5,-208(s0)
    1724:	0007c783          	lbu	a5,0(a5)
    1728:	00078713          	mv	a4,a5
    172c:	07500793          	li	a5,117
    1730:	08f71263          	bne	a4,a5,17b4 <vprintfmt+0x60c>
    1734:	f7442783          	lw	a5,-140(s0)
    1738:	00078c63          	beqz	a5,1750 <vprintfmt+0x5a8>
    173c:	f2843783          	ld	a5,-216(s0)
    1740:	00878713          	addi	a4,a5,8
    1744:	f2e43423          	sd	a4,-216(s0)
    1748:	0007b783          	ld	a5,0(a5)
    174c:	0140006f          	j	1760 <vprintfmt+0x5b8>
    1750:	f2843783          	ld	a5,-216(s0)
    1754:	00878713          	addi	a4,a5,8
    1758:	f2e43423          	sd	a4,-216(s0)
    175c:	0007a783          	lw	a5,0(a5)
    1760:	faf43423          	sd	a5,-88(s0)
    1764:	fa843583          	ld	a1,-88(s0)
    1768:	f3043783          	ld	a5,-208(s0)
    176c:	0007c783          	lbu	a5,0(a5)
    1770:	0007871b          	sext.w	a4,a5
    1774:	07500793          	li	a5,117
    1778:	40f707b3          	sub	a5,a4,a5
    177c:	00f037b3          	snez	a5,a5
    1780:	0ff7f793          	zext.b	a5,a5
    1784:	0007879b          	sext.w	a5,a5
    1788:	f7040713          	addi	a4,s0,-144
    178c:	00070693          	mv	a3,a4
    1790:	00078613          	mv	a2,a5
    1794:	f3843503          	ld	a0,-200(s0)
    1798:	f14ff0ef          	jal	eac <print_dec_int>
    179c:	00050793          	mv	a5,a0
    17a0:	fec42703          	lw	a4,-20(s0)
    17a4:	00f707bb          	addw	a5,a4,a5
    17a8:	fef42623          	sw	a5,-20(s0)
    17ac:	f6042823          	sw	zero,-144(s0)
    17b0:	1c00006f          	j	1970 <vprintfmt+0x7c8>
    17b4:	f3043783          	ld	a5,-208(s0)
    17b8:	0007c783          	lbu	a5,0(a5)
    17bc:	00078713          	mv	a4,a5
    17c0:	06e00793          	li	a5,110
    17c4:	04f71c63          	bne	a4,a5,181c <vprintfmt+0x674>
    17c8:	f7442783          	lw	a5,-140(s0)
    17cc:	02078463          	beqz	a5,17f4 <vprintfmt+0x64c>
    17d0:	f2843783          	ld	a5,-216(s0)
    17d4:	00878713          	addi	a4,a5,8
    17d8:	f2e43423          	sd	a4,-216(s0)
    17dc:	0007b783          	ld	a5,0(a5)
    17e0:	faf43823          	sd	a5,-80(s0)
    17e4:	fec42703          	lw	a4,-20(s0)
    17e8:	fb043783          	ld	a5,-80(s0)
    17ec:	00e7b023          	sd	a4,0(a5)
    17f0:	0240006f          	j	1814 <vprintfmt+0x66c>
    17f4:	f2843783          	ld	a5,-216(s0)
    17f8:	00878713          	addi	a4,a5,8
    17fc:	f2e43423          	sd	a4,-216(s0)
    1800:	0007b783          	ld	a5,0(a5)
    1804:	faf43c23          	sd	a5,-72(s0)
    1808:	fb843783          	ld	a5,-72(s0)
    180c:	fec42703          	lw	a4,-20(s0)
    1810:	00e7a023          	sw	a4,0(a5)
    1814:	f6042823          	sw	zero,-144(s0)
    1818:	1580006f          	j	1970 <vprintfmt+0x7c8>
    181c:	f3043783          	ld	a5,-208(s0)
    1820:	0007c783          	lbu	a5,0(a5)
    1824:	00078713          	mv	a4,a5
    1828:	07300793          	li	a5,115
    182c:	02f71e63          	bne	a4,a5,1868 <vprintfmt+0x6c0>
    1830:	f2843783          	ld	a5,-216(s0)
    1834:	00878713          	addi	a4,a5,8
    1838:	f2e43423          	sd	a4,-216(s0)
    183c:	0007b783          	ld	a5,0(a5)
    1840:	fcf43023          	sd	a5,-64(s0)
    1844:	fc043583          	ld	a1,-64(s0)
    1848:	f3843503          	ld	a0,-200(s0)
    184c:	dd8ff0ef          	jal	e24 <puts_wo_nl>
    1850:	00050793          	mv	a5,a0
    1854:	fec42703          	lw	a4,-20(s0)
    1858:	00f707bb          	addw	a5,a4,a5
    185c:	fef42623          	sw	a5,-20(s0)
    1860:	f6042823          	sw	zero,-144(s0)
    1864:	10c0006f          	j	1970 <vprintfmt+0x7c8>
    1868:	f3043783          	ld	a5,-208(s0)
    186c:	0007c783          	lbu	a5,0(a5)
    1870:	00078713          	mv	a4,a5
    1874:	06300793          	li	a5,99
    1878:	02f71e63          	bne	a4,a5,18b4 <vprintfmt+0x70c>
    187c:	f2843783          	ld	a5,-216(s0)
    1880:	00878713          	addi	a4,a5,8
    1884:	f2e43423          	sd	a4,-216(s0)
    1888:	0007a783          	lw	a5,0(a5)
    188c:	fcf42623          	sw	a5,-52(s0)
    1890:	fcc42703          	lw	a4,-52(s0)
    1894:	f3843783          	ld	a5,-200(s0)
    1898:	00070513          	mv	a0,a4
    189c:	000780e7          	jalr	a5
    18a0:	fec42783          	lw	a5,-20(s0)
    18a4:	0017879b          	addiw	a5,a5,1
    18a8:	fef42623          	sw	a5,-20(s0)
    18ac:	f6042823          	sw	zero,-144(s0)
    18b0:	0c00006f          	j	1970 <vprintfmt+0x7c8>
    18b4:	f3043783          	ld	a5,-208(s0)
    18b8:	0007c783          	lbu	a5,0(a5)
    18bc:	00078713          	mv	a4,a5
    18c0:	02500793          	li	a5,37
    18c4:	02f71263          	bne	a4,a5,18e8 <vprintfmt+0x740>
    18c8:	f3843783          	ld	a5,-200(s0)
    18cc:	02500513          	li	a0,37
    18d0:	000780e7          	jalr	a5
    18d4:	fec42783          	lw	a5,-20(s0)
    18d8:	0017879b          	addiw	a5,a5,1
    18dc:	fef42623          	sw	a5,-20(s0)
    18e0:	f6042823          	sw	zero,-144(s0)
    18e4:	08c0006f          	j	1970 <vprintfmt+0x7c8>
    18e8:	f3043783          	ld	a5,-208(s0)
    18ec:	0007c783          	lbu	a5,0(a5)
    18f0:	0007871b          	sext.w	a4,a5
    18f4:	f3843783          	ld	a5,-200(s0)
    18f8:	00070513          	mv	a0,a4
    18fc:	000780e7          	jalr	a5
    1900:	fec42783          	lw	a5,-20(s0)
    1904:	0017879b          	addiw	a5,a5,1
    1908:	fef42623          	sw	a5,-20(s0)
    190c:	f6042823          	sw	zero,-144(s0)
    1910:	0600006f          	j	1970 <vprintfmt+0x7c8>
    1914:	f3043783          	ld	a5,-208(s0)
    1918:	0007c783          	lbu	a5,0(a5)
    191c:	00078713          	mv	a4,a5
    1920:	02500793          	li	a5,37
    1924:	02f71463          	bne	a4,a5,194c <vprintfmt+0x7a4>
    1928:	f6043823          	sd	zero,-144(s0)
    192c:	f6043c23          	sd	zero,-136(s0)
    1930:	f8043023          	sd	zero,-128(s0)
    1934:	f8043423          	sd	zero,-120(s0)
    1938:	00100793          	li	a5,1
    193c:	f6f42823          	sw	a5,-144(s0)
    1940:	fff00793          	li	a5,-1
    1944:	f8f42623          	sw	a5,-116(s0)
    1948:	0280006f          	j	1970 <vprintfmt+0x7c8>
    194c:	f3043783          	ld	a5,-208(s0)
    1950:	0007c783          	lbu	a5,0(a5)
    1954:	0007871b          	sext.w	a4,a5
    1958:	f3843783          	ld	a5,-200(s0)
    195c:	00070513          	mv	a0,a4
    1960:	000780e7          	jalr	a5
    1964:	fec42783          	lw	a5,-20(s0)
    1968:	0017879b          	addiw	a5,a5,1
    196c:	fef42623          	sw	a5,-20(s0)
    1970:	f3043783          	ld	a5,-208(s0)
    1974:	00178793          	addi	a5,a5,1
    1978:	f2f43823          	sd	a5,-208(s0)
    197c:	f3043783          	ld	a5,-208(s0)
    1980:	0007c783          	lbu	a5,0(a5)
    1984:	84079ce3          	bnez	a5,11dc <vprintfmt+0x34>
    1988:	fec42783          	lw	a5,-20(s0)
    198c:	00078513          	mv	a0,a5
    1990:	0d813083          	ld	ra,216(sp)
    1994:	0d013403          	ld	s0,208(sp)
    1998:	0e010113          	addi	sp,sp,224
    199c:	00008067          	ret

Disassembly of section .text.printf:

00000000000019a0 <printf>:
    19a0:	f8010113          	addi	sp,sp,-128
    19a4:	02113c23          	sd	ra,56(sp)
    19a8:	02813823          	sd	s0,48(sp)
    19ac:	04010413          	addi	s0,sp,64
    19b0:	fca43423          	sd	a0,-56(s0)
    19b4:	00b43423          	sd	a1,8(s0)
    19b8:	00c43823          	sd	a2,16(s0)
    19bc:	00d43c23          	sd	a3,24(s0)
    19c0:	02e43023          	sd	a4,32(s0)
    19c4:	02f43423          	sd	a5,40(s0)
    19c8:	03043823          	sd	a6,48(s0)
    19cc:	03143c23          	sd	a7,56(s0)
    19d0:	fe042623          	sw	zero,-20(s0)
    19d4:	04040793          	addi	a5,s0,64
    19d8:	fcf43023          	sd	a5,-64(s0)
    19dc:	fc043783          	ld	a5,-64(s0)
    19e0:	fc878793          	addi	a5,a5,-56
    19e4:	fcf43823          	sd	a5,-48(s0)
    19e8:	fd043783          	ld	a5,-48(s0)
    19ec:	00078613          	mv	a2,a5
    19f0:	fc843583          	ld	a1,-56(s0)
    19f4:	fffff517          	auipc	a0,0xfffff
    19f8:	0fc50513          	addi	a0,a0,252 # af0 <putc>
    19fc:	facff0ef          	jal	11a8 <vprintfmt>
    1a00:	00050793          	mv	a5,a0
    1a04:	fef42623          	sw	a5,-20(s0)
    1a08:	00100793          	li	a5,1
    1a0c:	fef43023          	sd	a5,-32(s0)
    1a10:	00001797          	auipc	a5,0x1
    1a14:	7d878793          	addi	a5,a5,2008 # 31e8 <tail>
    1a18:	0007a783          	lw	a5,0(a5)
    1a1c:	0017871b          	addiw	a4,a5,1
    1a20:	0007069b          	sext.w	a3,a4
    1a24:	00001717          	auipc	a4,0x1
    1a28:	7c470713          	addi	a4,a4,1988 # 31e8 <tail>
    1a2c:	00d72023          	sw	a3,0(a4)
    1a30:	00001717          	auipc	a4,0x1
    1a34:	7c070713          	addi	a4,a4,1984 # 31f0 <buffer>
    1a38:	00f707b3          	add	a5,a4,a5
    1a3c:	00078023          	sb	zero,0(a5)
    1a40:	00001797          	auipc	a5,0x1
    1a44:	7a878793          	addi	a5,a5,1960 # 31e8 <tail>
    1a48:	0007af03          	lw	t5,0(a5)
    1a4c:	fe043e03          	ld	t3,-32(s0)
    1a50:	00001e97          	auipc	t4,0x1
    1a54:	7a0e8e93          	addi	t4,t4,1952 # 31f0 <buffer>
    1a58:	fd843783          	ld	a5,-40(s0)
    1a5c:	00078313          	mv	t1,a5
    1a60:	04000893          	li	a7,64
    1a64:	000e0513          	mv	a0,t3
    1a68:	000e8593          	mv	a1,t4
    1a6c:	000f0613          	mv	a2,t5
    1a70:	00000073          	ecall
    1a74:	00050313          	mv	t1,a0
    1a78:	fc643c23          	sd	t1,-40(s0)
    1a7c:	00001797          	auipc	a5,0x1
    1a80:	76c78793          	addi	a5,a5,1900 # 31e8 <tail>
    1a84:	0007a023          	sw	zero,0(a5)
    1a88:	fec42783          	lw	a5,-20(s0)
    1a8c:	00078513          	mv	a0,a5
    1a90:	03813083          	ld	ra,56(sp)
    1a94:	03013403          	ld	s0,48(sp)
    1a98:	08010113          	addi	sp,sp,128
    1a9c:	00008067          	ret

Disassembly of section .text.strlen:

0000000000001aa0 <strlen>:
    1aa0:	fd010113          	addi	sp,sp,-48
    1aa4:	02813423          	sd	s0,40(sp)
    1aa8:	03010413          	addi	s0,sp,48
    1aac:	fca43c23          	sd	a0,-40(s0)
    1ab0:	fe043423          	sd	zero,-24(s0)
    1ab4:	0100006f          	j	1ac4 <strlen+0x24>
    1ab8:	fe843783          	ld	a5,-24(s0)
    1abc:	00178793          	addi	a5,a5,1
    1ac0:	fef43423          	sd	a5,-24(s0)
    1ac4:	fd843783          	ld	a5,-40(s0)
    1ac8:	00178713          	addi	a4,a5,1
    1acc:	fce43c23          	sd	a4,-40(s0)
    1ad0:	0007c783          	lbu	a5,0(a5)
    1ad4:	fe0792e3          	bnez	a5,1ab8 <strlen+0x18>
    1ad8:	fe843783          	ld	a5,-24(s0)
    1adc:	00078513          	mv	a0,a5
    1ae0:	02813403          	ld	s0,40(sp)
    1ae4:	03010113          	addi	sp,sp,48
    1ae8:	00008067          	ret

Disassembly of section .text.write:

0000000000001aec <write>:
    1aec:	fb010113          	addi	sp,sp,-80
    1af0:	04813423          	sd	s0,72(sp)
    1af4:	05010413          	addi	s0,sp,80
    1af8:	00050693          	mv	a3,a0
    1afc:	fcb43023          	sd	a1,-64(s0)
    1b00:	fac43c23          	sd	a2,-72(s0)
    1b04:	fcd42623          	sw	a3,-52(s0)
    1b08:	00010693          	mv	a3,sp
    1b0c:	00068f93          	mv	t6,a3
    1b10:	fb843683          	ld	a3,-72(s0)
    1b14:	00168693          	addi	a3,a3,1
    1b18:	00068613          	mv	a2,a3
    1b1c:	fff60613          	addi	a2,a2,-1
    1b20:	fec43023          	sd	a2,-32(s0)
    1b24:	00068e13          	mv	t3,a3
    1b28:	00000e93          	li	t4,0
    1b2c:	03de5613          	srli	a2,t3,0x3d
    1b30:	003e9893          	slli	a7,t4,0x3
    1b34:	011668b3          	or	a7,a2,a7
    1b38:	003e1813          	slli	a6,t3,0x3
    1b3c:	00068313          	mv	t1,a3
    1b40:	00000393          	li	t2,0
    1b44:	03d35613          	srli	a2,t1,0x3d
    1b48:	00339793          	slli	a5,t2,0x3
    1b4c:	00f667b3          	or	a5,a2,a5
    1b50:	00331713          	slli	a4,t1,0x3
    1b54:	00f68793          	addi	a5,a3,15
    1b58:	0047d793          	srli	a5,a5,0x4
    1b5c:	00479793          	slli	a5,a5,0x4
    1b60:	40f10133          	sub	sp,sp,a5
    1b64:	00010793          	mv	a5,sp
    1b68:	00078793          	mv	a5,a5
    1b6c:	fcf43c23          	sd	a5,-40(s0)
    1b70:	fe042623          	sw	zero,-20(s0)
    1b74:	0300006f          	j	1ba4 <write+0xb8>
    1b78:	fec42783          	lw	a5,-20(s0)
    1b7c:	fc043703          	ld	a4,-64(s0)
    1b80:	00f707b3          	add	a5,a4,a5
    1b84:	0007c703          	lbu	a4,0(a5)
    1b88:	fd843683          	ld	a3,-40(s0)
    1b8c:	fec42783          	lw	a5,-20(s0)
    1b90:	00f687b3          	add	a5,a3,a5
    1b94:	00e78023          	sb	a4,0(a5)
    1b98:	fec42783          	lw	a5,-20(s0)
    1b9c:	0017879b          	addiw	a5,a5,1
    1ba0:	fef42623          	sw	a5,-20(s0)
    1ba4:	fec42783          	lw	a5,-20(s0)
    1ba8:	fb843703          	ld	a4,-72(s0)
    1bac:	fce7e6e3          	bltu	a5,a4,1b78 <write+0x8c>
    1bb0:	fd843703          	ld	a4,-40(s0)
    1bb4:	fb843783          	ld	a5,-72(s0)
    1bb8:	00f707b3          	add	a5,a4,a5
    1bbc:	00078023          	sb	zero,0(a5)
    1bc0:	fcc42e03          	lw	t3,-52(s0)
    1bc4:	fd843e83          	ld	t4,-40(s0)
    1bc8:	fb843f03          	ld	t5,-72(s0)
    1bcc:	fd043783          	ld	a5,-48(s0)
    1bd0:	00078313          	mv	t1,a5
    1bd4:	04000893          	li	a7,64
    1bd8:	000e0513          	mv	a0,t3
    1bdc:	000e8593          	mv	a1,t4
    1be0:	000f0613          	mv	a2,t5
    1be4:	00000073          	ecall
    1be8:	00050313          	mv	t1,a0
    1bec:	fc643823          	sd	t1,-48(s0)
    1bf0:	fd043783          	ld	a5,-48(s0)
    1bf4:	0007879b          	sext.w	a5,a5
    1bf8:	000f8113          	mv	sp,t6
    1bfc:	00078513          	mv	a0,a5
    1c00:	fb040113          	addi	sp,s0,-80
    1c04:	04813403          	ld	s0,72(sp)
    1c08:	05010113          	addi	sp,sp,80
    1c0c:	00008067          	ret

Disassembly of section .text.read:

0000000000001c10 <read>:
    1c10:	fc010113          	addi	sp,sp,-64
    1c14:	02813c23          	sd	s0,56(sp)
    1c18:	04010413          	addi	s0,sp,64
    1c1c:	00050793          	mv	a5,a0
    1c20:	fcb43823          	sd	a1,-48(s0)
    1c24:	fcc43423          	sd	a2,-56(s0)
    1c28:	fcf42e23          	sw	a5,-36(s0)
    1c2c:	fdc42e03          	lw	t3,-36(s0)
    1c30:	fd043e83          	ld	t4,-48(s0)
    1c34:	fc843f03          	ld	t5,-56(s0)
    1c38:	fe843783          	ld	a5,-24(s0)
    1c3c:	00078313          	mv	t1,a5
    1c40:	03f00893          	li	a7,63
    1c44:	000e0513          	mv	a0,t3
    1c48:	000e8593          	mv	a1,t4
    1c4c:	000f0613          	mv	a2,t5
    1c50:	00000073          	ecall
    1c54:	00050313          	mv	t1,a0
    1c58:	fe643423          	sd	t1,-24(s0)
    1c5c:	fe843783          	ld	a5,-24(s0)
    1c60:	0007879b          	sext.w	a5,a5
    1c64:	00078513          	mv	a0,a5
    1c68:	03813403          	ld	s0,56(sp)
    1c6c:	04010113          	addi	sp,sp,64
    1c70:	00008067          	ret

Disassembly of section .text.sys_openat:

0000000000001c74 <sys_openat>:
    1c74:	fd010113          	addi	sp,sp,-48
    1c78:	02813423          	sd	s0,40(sp)
    1c7c:	03010413          	addi	s0,sp,48
    1c80:	00050793          	mv	a5,a0
    1c84:	fcb43823          	sd	a1,-48(s0)
    1c88:	00060713          	mv	a4,a2
    1c8c:	fcf42e23          	sw	a5,-36(s0)
    1c90:	00070793          	mv	a5,a4
    1c94:	fcf42c23          	sw	a5,-40(s0)
    1c98:	fdc42e03          	lw	t3,-36(s0)
    1c9c:	fd842f03          	lw	t5,-40(s0)
    1ca0:	fd043e83          	ld	t4,-48(s0)
    1ca4:	fe843783          	ld	a5,-24(s0)
    1ca8:	00078313          	mv	t1,a5
    1cac:	03800893          	li	a7,56
    1cb0:	000e0513          	mv	a0,t3
    1cb4:	000e8593          	mv	a1,t4
    1cb8:	000f0613          	mv	a2,t5
    1cbc:	00000073          	ecall
    1cc0:	00050313          	mv	t1,a0
    1cc4:	fe643423          	sd	t1,-24(s0)
    1cc8:	fe843783          	ld	a5,-24(s0)
    1ccc:	0007879b          	sext.w	a5,a5
    1cd0:	00078513          	mv	a0,a5
    1cd4:	02813403          	ld	s0,40(sp)
    1cd8:	03010113          	addi	sp,sp,48
    1cdc:	00008067          	ret

Disassembly of section .text.open:

0000000000001ce0 <open>:
    1ce0:	fe010113          	addi	sp,sp,-32
    1ce4:	00113c23          	sd	ra,24(sp)
    1ce8:	00813823          	sd	s0,16(sp)
    1cec:	02010413          	addi	s0,sp,32
    1cf0:	fea43423          	sd	a0,-24(s0)
    1cf4:	00058793          	mv	a5,a1
    1cf8:	fef42223          	sw	a5,-28(s0)
    1cfc:	fe442783          	lw	a5,-28(s0)
    1d00:	00078613          	mv	a2,a5
    1d04:	fe843583          	ld	a1,-24(s0)
    1d08:	f9c00513          	li	a0,-100
    1d0c:	f69ff0ef          	jal	1c74 <sys_openat>
    1d10:	00050793          	mv	a5,a0
    1d14:	00078513          	mv	a0,a5
    1d18:	01813083          	ld	ra,24(sp)
    1d1c:	01013403          	ld	s0,16(sp)
    1d20:	02010113          	addi	sp,sp,32
    1d24:	00008067          	ret

Disassembly of section .text.close:

0000000000001d28 <close>:
    1d28:	fd010113          	addi	sp,sp,-48
    1d2c:	02813423          	sd	s0,40(sp)
    1d30:	03010413          	addi	s0,sp,48
    1d34:	00050793          	mv	a5,a0
    1d38:	fcf42e23          	sw	a5,-36(s0)
    1d3c:	fdc42e03          	lw	t3,-36(s0)
    1d40:	fe843783          	ld	a5,-24(s0)
    1d44:	00078313          	mv	t1,a5
    1d48:	03900893          	li	a7,57
    1d4c:	000e0513          	mv	a0,t3
    1d50:	00000073          	ecall
    1d54:	00050313          	mv	t1,a0
    1d58:	fe643423          	sd	t1,-24(s0)
    1d5c:	fe843783          	ld	a5,-24(s0)
    1d60:	0007879b          	sext.w	a5,a5
    1d64:	00078513          	mv	a0,a5
    1d68:	02813403          	ld	s0,40(sp)
    1d6c:	03010113          	addi	sp,sp,48
    1d70:	00008067          	ret

Disassembly of section .text.lseek:

0000000000001d74 <lseek>:
    1d74:	fd010113          	addi	sp,sp,-48
    1d78:	02813423          	sd	s0,40(sp)
    1d7c:	03010413          	addi	s0,sp,48
    1d80:	00050793          	mv	a5,a0
    1d84:	00058693          	mv	a3,a1
    1d88:	00060713          	mv	a4,a2
    1d8c:	fcf42e23          	sw	a5,-36(s0)
    1d90:	00068793          	mv	a5,a3
    1d94:	fcf42c23          	sw	a5,-40(s0)
    1d98:	00070793          	mv	a5,a4
    1d9c:	fcf42a23          	sw	a5,-44(s0)
    1da0:	fdc42e03          	lw	t3,-36(s0)
    1da4:	fd842e83          	lw	t4,-40(s0)
    1da8:	fd442f03          	lw	t5,-44(s0)
    1dac:	fe843783          	ld	a5,-24(s0)
    1db0:	00078313          	mv	t1,a5
    1db4:	03e00893          	li	a7,62
    1db8:	000e0513          	mv	a0,t3
    1dbc:	000e8593          	mv	a1,t4
    1dc0:	000f0613          	mv	a2,t5
    1dc4:	00000073          	ecall
    1dc8:	00050313          	mv	t1,a0
    1dcc:	fe643423          	sd	t1,-24(s0)
    1dd0:	fe843783          	ld	a5,-24(s0)
    1dd4:	0007879b          	sext.w	a5,a5
    1dd8:	00078513          	mv	a0,a5
    1ddc:	02813403          	ld	s0,40(sp)
    1de0:	03010113          	addi	sp,sp,48
    1de4:	00008067          	ret
