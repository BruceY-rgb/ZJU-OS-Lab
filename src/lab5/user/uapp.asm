
uapp:     file format elf64-littleriscv


Disassembly of section .text:

00000000000100e8 <_start>:
   100e8:	0c00006f          	j	101a8 <main>

00000000000100ec <getpid>:
   100ec:	fe010113          	addi	sp,sp,-32
   100f0:	00813c23          	sd	s0,24(sp)
   100f4:	02010413          	addi	s0,sp,32
   100f8:	fe843783          	ld	a5,-24(s0)
   100fc:	0ac00893          	li	a7,172
   10100:	00000073          	ecall
   10104:	00050793          	mv	a5,a0
   10108:	fef43423          	sd	a5,-24(s0)
   1010c:	fe843783          	ld	a5,-24(s0)
   10110:	00078513          	mv	a0,a5
   10114:	01813403          	ld	s0,24(sp)
   10118:	02010113          	addi	sp,sp,32
   1011c:	00008067          	ret

0000000000010120 <fork>:
   10120:	fe010113          	addi	sp,sp,-32
   10124:	00813c23          	sd	s0,24(sp)
   10128:	02010413          	addi	s0,sp,32
   1012c:	fe843783          	ld	a5,-24(s0)
   10130:	0dc00893          	li	a7,220
   10134:	00000073          	ecall
   10138:	00050793          	mv	a5,a0
   1013c:	fef43423          	sd	a5,-24(s0)
   10140:	fe843783          	ld	a5,-24(s0)
   10144:	00078513          	mv	a0,a5
   10148:	01813403          	ld	s0,24(sp)
   1014c:	02010113          	addi	sp,sp,32
   10150:	00008067          	ret

0000000000010154 <wait>:
   10154:	fd010113          	addi	sp,sp,-48
   10158:	02813423          	sd	s0,40(sp)
   1015c:	03010413          	addi	s0,sp,48
   10160:	00050793          	mv	a5,a0
   10164:	fcf42e23          	sw	a5,-36(s0)
   10168:	fe042623          	sw	zero,-20(s0)
   1016c:	0100006f          	j	1017c <wait+0x28>
   10170:	fec42783          	lw	a5,-20(s0)
   10174:	0017879b          	addiw	a5,a5,1
   10178:	fef42623          	sw	a5,-20(s0)
   1017c:	fec42783          	lw	a5,-20(s0)
   10180:	00078713          	mv	a4,a5
   10184:	fdc42783          	lw	a5,-36(s0)
   10188:	0007071b          	sext.w	a4,a4
   1018c:	0007879b          	sext.w	a5,a5
   10190:	fef760e3          	bltu	a4,a5,10170 <wait+0x1c>
   10194:	00000013          	nop
   10198:	00000013          	nop
   1019c:	02813403          	ld	s0,40(sp)
   101a0:	03010113          	addi	sp,sp,48
   101a4:	00008067          	ret

00000000000101a8 <main>:
   101a8:	fe010113          	addi	sp,sp,-32
   101ac:	00113c23          	sd	ra,24(sp)
   101b0:	00813823          	sd	s0,16(sp)
   101b4:	02010413          	addi	s0,sp,32
   101b8:	fe042623          	sw	zero,-20(s0)
   101bc:	0500006f          	j	1020c <main+0x64>
   101c0:	00000097          	auipc	ra,0x0
   101c4:	f2c080e7          	jalr	-212(ra) # 100ec <getpid>
   101c8:	00050593          	mv	a1,a0
   101cc:	00002797          	auipc	a5,0x2
   101d0:	e3478793          	addi	a5,a5,-460 # 12000 <global_variable>
   101d4:	0007a783          	lw	a5,0(a5)
   101d8:	0017871b          	addiw	a4,a5,1
   101dc:	0007069b          	sext.w	a3,a4
   101e0:	00002717          	auipc	a4,0x2
   101e4:	e2070713          	addi	a4,a4,-480 # 12000 <global_variable>
   101e8:	00d72023          	sw	a3,0(a4)
   101ec:	00078613          	mv	a2,a5
   101f0:	00001517          	auipc	a0,0x1
   101f4:	23050513          	addi	a0,a0,560 # 11420 <printf+0x100>
   101f8:	00001097          	auipc	ra,0x1
   101fc:	128080e7          	jalr	296(ra) # 11320 <printf>
   10200:	fec42783          	lw	a5,-20(s0)
   10204:	0017879b          	addiw	a5,a5,1
   10208:	fef42623          	sw	a5,-20(s0)
   1020c:	fec42783          	lw	a5,-20(s0)
   10210:	0007871b          	sext.w	a4,a5
   10214:	00200793          	li	a5,2
   10218:	fae7d4e3          	bge	a5,a4,101c0 <main+0x18>
   1021c:	00002717          	auipc	a4,0x2
   10220:	dec70713          	addi	a4,a4,-532 # 12008 <placeholder>
   10224:	000017b7          	lui	a5,0x1
   10228:	00f707b3          	add	a5,a4,a5
   1022c:	05a00713          	li	a4,90
   10230:	00e78023          	sb	a4,0(a5) # 1000 <_start-0xf0e8>
   10234:	00002717          	auipc	a4,0x2
   10238:	dd470713          	addi	a4,a4,-556 # 12008 <placeholder>
   1023c:	000017b7          	lui	a5,0x1
   10240:	00f707b3          	add	a5,a4,a5
   10244:	04a00713          	li	a4,74
   10248:	00e780a3          	sb	a4,1(a5) # 1001 <_start-0xf0e7>
   1024c:	00002717          	auipc	a4,0x2
   10250:	dbc70713          	addi	a4,a4,-580 # 12008 <placeholder>
   10254:	000017b7          	lui	a5,0x1
   10258:	00f707b3          	add	a5,a4,a5
   1025c:	05500713          	li	a4,85
   10260:	00e78123          	sb	a4,2(a5) # 1002 <_start-0xf0e6>
   10264:	00002717          	auipc	a4,0x2
   10268:	da470713          	addi	a4,a4,-604 # 12008 <placeholder>
   1026c:	000017b7          	lui	a5,0x1
   10270:	00f707b3          	add	a5,a4,a5
   10274:	02000713          	li	a4,32
   10278:	00e781a3          	sb	a4,3(a5) # 1003 <_start-0xf0e5>
   1027c:	00002717          	auipc	a4,0x2
   10280:	d8c70713          	addi	a4,a4,-628 # 12008 <placeholder>
   10284:	000017b7          	lui	a5,0x1
   10288:	00f707b3          	add	a5,a4,a5
   1028c:	04f00713          	li	a4,79
   10290:	00e78223          	sb	a4,4(a5) # 1004 <_start-0xf0e4>
   10294:	00002717          	auipc	a4,0x2
   10298:	d7470713          	addi	a4,a4,-652 # 12008 <placeholder>
   1029c:	000017b7          	lui	a5,0x1
   102a0:	00f707b3          	add	a5,a4,a5
   102a4:	05300713          	li	a4,83
   102a8:	00e782a3          	sb	a4,5(a5) # 1005 <_start-0xf0e3>
   102ac:	00002717          	auipc	a4,0x2
   102b0:	d5c70713          	addi	a4,a4,-676 # 12008 <placeholder>
   102b4:	000017b7          	lui	a5,0x1
   102b8:	00f707b3          	add	a5,a4,a5
   102bc:	02000713          	li	a4,32
   102c0:	00e78323          	sb	a4,6(a5) # 1006 <_start-0xf0e2>
   102c4:	00002717          	auipc	a4,0x2
   102c8:	d4470713          	addi	a4,a4,-700 # 12008 <placeholder>
   102cc:	000017b7          	lui	a5,0x1
   102d0:	00f707b3          	add	a5,a4,a5
   102d4:	04c00713          	li	a4,76
   102d8:	00e783a3          	sb	a4,7(a5) # 1007 <_start-0xf0e1>
   102dc:	00002717          	auipc	a4,0x2
   102e0:	d2c70713          	addi	a4,a4,-724 # 12008 <placeholder>
   102e4:	000017b7          	lui	a5,0x1
   102e8:	00f707b3          	add	a5,a4,a5
   102ec:	06100713          	li	a4,97
   102f0:	00e78423          	sb	a4,8(a5) # 1008 <_start-0xf0e0>
   102f4:	00002717          	auipc	a4,0x2
   102f8:	d1470713          	addi	a4,a4,-748 # 12008 <placeholder>
   102fc:	000017b7          	lui	a5,0x1
   10300:	00f707b3          	add	a5,a4,a5
   10304:	06200713          	li	a4,98
   10308:	00e784a3          	sb	a4,9(a5) # 1009 <_start-0xf0df>
   1030c:	00002717          	auipc	a4,0x2
   10310:	cfc70713          	addi	a4,a4,-772 # 12008 <placeholder>
   10314:	000017b7          	lui	a5,0x1
   10318:	00f707b3          	add	a5,a4,a5
   1031c:	03500713          	li	a4,53
   10320:	00e78523          	sb	a4,10(a5) # 100a <_start-0xf0de>
   10324:	00002717          	auipc	a4,0x2
   10328:	ce470713          	addi	a4,a4,-796 # 12008 <placeholder>
   1032c:	000017b7          	lui	a5,0x1
   10330:	00f707b3          	add	a5,a4,a5
   10334:	000785a3          	sb	zero,11(a5) # 100b <_start-0xf0dd>
   10338:	00000097          	auipc	ra,0x0
   1033c:	de8080e7          	jalr	-536(ra) # 10120 <fork>
   10340:	00050793          	mv	a5,a0
   10344:	fef42423          	sw	a5,-24(s0)
   10348:	fe842783          	lw	a5,-24(s0)
   1034c:	0007879b          	sext.w	a5,a5
   10350:	08079263          	bnez	a5,103d4 <main+0x22c>
   10354:	00000097          	auipc	ra,0x0
   10358:	d98080e7          	jalr	-616(ra) # 100ec <getpid>
   1035c:	00050793          	mv	a5,a0
   10360:	00003617          	auipc	a2,0x3
   10364:	ca860613          	addi	a2,a2,-856 # 13008 <__global_pointer$+0x808>
   10368:	00078593          	mv	a1,a5
   1036c:	00001517          	auipc	a0,0x1
   10370:	0ec50513          	addi	a0,a0,236 # 11458 <printf+0x138>
   10374:	00001097          	auipc	ra,0x1
   10378:	fac080e7          	jalr	-84(ra) # 11320 <printf>
   1037c:	00000097          	auipc	ra,0x0
   10380:	d70080e7          	jalr	-656(ra) # 100ec <getpid>
   10384:	00050593          	mv	a1,a0
   10388:	00002797          	auipc	a5,0x2
   1038c:	c7878793          	addi	a5,a5,-904 # 12000 <global_variable>
   10390:	0007a783          	lw	a5,0(a5)
   10394:	0017871b          	addiw	a4,a5,1
   10398:	0007069b          	sext.w	a3,a4
   1039c:	00002717          	auipc	a4,0x2
   103a0:	c6470713          	addi	a4,a4,-924 # 12000 <global_variable>
   103a4:	00d72023          	sw	a3,0(a4)
   103a8:	00078613          	mv	a2,a5
   103ac:	00001517          	auipc	a0,0x1
   103b0:	0dc50513          	addi	a0,a0,220 # 11488 <printf+0x168>
   103b4:	00001097          	auipc	ra,0x1
   103b8:	f6c080e7          	jalr	-148(ra) # 11320 <printf>
   103bc:	500007b7          	lui	a5,0x50000
   103c0:	fff78513          	addi	a0,a5,-1 # 4fffffff <__BSS_END__+0x4ffebc07>
   103c4:	00000097          	auipc	ra,0x0
   103c8:	d90080e7          	jalr	-624(ra) # 10154 <wait>
   103cc:	00000013          	nop
   103d0:	fadff06f          	j	1037c <main+0x1d4>
   103d4:	00000097          	auipc	ra,0x0
   103d8:	d18080e7          	jalr	-744(ra) # 100ec <getpid>
   103dc:	00050793          	mv	a5,a0
   103e0:	00003617          	auipc	a2,0x3
   103e4:	c2860613          	addi	a2,a2,-984 # 13008 <__global_pointer$+0x808>
   103e8:	00078593          	mv	a1,a5
   103ec:	00001517          	auipc	a0,0x1
   103f0:	0d450513          	addi	a0,a0,212 # 114c0 <printf+0x1a0>
   103f4:	00001097          	auipc	ra,0x1
   103f8:	f2c080e7          	jalr	-212(ra) # 11320 <printf>
   103fc:	00000097          	auipc	ra,0x0
   10400:	cf0080e7          	jalr	-784(ra) # 100ec <getpid>
   10404:	00050593          	mv	a1,a0
   10408:	00002797          	auipc	a5,0x2
   1040c:	bf878793          	addi	a5,a5,-1032 # 12000 <global_variable>
   10410:	0007a783          	lw	a5,0(a5)
   10414:	0017871b          	addiw	a4,a5,1
   10418:	0007069b          	sext.w	a3,a4
   1041c:	00002717          	auipc	a4,0x2
   10420:	be470713          	addi	a4,a4,-1052 # 12000 <global_variable>
   10424:	00d72023          	sw	a3,0(a4)
   10428:	00078613          	mv	a2,a5
   1042c:	00001517          	auipc	a0,0x1
   10430:	0c450513          	addi	a0,a0,196 # 114f0 <printf+0x1d0>
   10434:	00001097          	auipc	ra,0x1
   10438:	eec080e7          	jalr	-276(ra) # 11320 <printf>
   1043c:	500007b7          	lui	a5,0x50000
   10440:	fff78513          	addi	a0,a5,-1 # 4fffffff <__BSS_END__+0x4ffebc07>
   10444:	00000097          	auipc	ra,0x0
   10448:	d10080e7          	jalr	-752(ra) # 10154 <wait>
   1044c:	00000013          	nop
   10450:	fadff06f          	j	103fc <main+0x254>

0000000000010454 <putc>:
   10454:	fe010113          	addi	sp,sp,-32
   10458:	00813c23          	sd	s0,24(sp)
   1045c:	02010413          	addi	s0,sp,32
   10460:	00050793          	mv	a5,a0
   10464:	fef42623          	sw	a5,-20(s0)
   10468:	00004797          	auipc	a5,0x4
   1046c:	ba078793          	addi	a5,a5,-1120 # 14008 <tail>
   10470:	0007a783          	lw	a5,0(a5)
   10474:	0017871b          	addiw	a4,a5,1
   10478:	0007069b          	sext.w	a3,a4
   1047c:	00004717          	auipc	a4,0x4
   10480:	b8c70713          	addi	a4,a4,-1140 # 14008 <tail>
   10484:	00d72023          	sw	a3,0(a4)
   10488:	fec42703          	lw	a4,-20(s0)
   1048c:	0ff77713          	zext.b	a4,a4
   10490:	00004697          	auipc	a3,0x4
   10494:	b8068693          	addi	a3,a3,-1152 # 14010 <buffer>
   10498:	00f687b3          	add	a5,a3,a5
   1049c:	00e78023          	sb	a4,0(a5)
   104a0:	fec42783          	lw	a5,-20(s0)
   104a4:	0ff7f793          	zext.b	a5,a5
   104a8:	0007879b          	sext.w	a5,a5
   104ac:	00078513          	mv	a0,a5
   104b0:	01813403          	ld	s0,24(sp)
   104b4:	02010113          	addi	sp,sp,32
   104b8:	00008067          	ret

00000000000104bc <isspace>:
   104bc:	fe010113          	addi	sp,sp,-32
   104c0:	00813c23          	sd	s0,24(sp)
   104c4:	02010413          	addi	s0,sp,32
   104c8:	00050793          	mv	a5,a0
   104cc:	fef42623          	sw	a5,-20(s0)
   104d0:	fec42783          	lw	a5,-20(s0)
   104d4:	0007871b          	sext.w	a4,a5
   104d8:	02000793          	li	a5,32
   104dc:	02f70263          	beq	a4,a5,10500 <isspace+0x44>
   104e0:	fec42783          	lw	a5,-20(s0)
   104e4:	0007871b          	sext.w	a4,a5
   104e8:	00800793          	li	a5,8
   104ec:	00e7de63          	bge	a5,a4,10508 <isspace+0x4c>
   104f0:	fec42783          	lw	a5,-20(s0)
   104f4:	0007871b          	sext.w	a4,a5
   104f8:	00d00793          	li	a5,13
   104fc:	00e7c663          	blt	a5,a4,10508 <isspace+0x4c>
   10500:	00100793          	li	a5,1
   10504:	0080006f          	j	1050c <isspace+0x50>
   10508:	00000793          	li	a5,0
   1050c:	00078513          	mv	a0,a5
   10510:	01813403          	ld	s0,24(sp)
   10514:	02010113          	addi	sp,sp,32
   10518:	00008067          	ret

000000000001051c <strtol>:
   1051c:	fb010113          	addi	sp,sp,-80
   10520:	04113423          	sd	ra,72(sp)
   10524:	04813023          	sd	s0,64(sp)
   10528:	05010413          	addi	s0,sp,80
   1052c:	fca43423          	sd	a0,-56(s0)
   10530:	fcb43023          	sd	a1,-64(s0)
   10534:	00060793          	mv	a5,a2
   10538:	faf42e23          	sw	a5,-68(s0)
   1053c:	fe043423          	sd	zero,-24(s0)
   10540:	fe0403a3          	sb	zero,-25(s0)
   10544:	fc843783          	ld	a5,-56(s0)
   10548:	fcf43c23          	sd	a5,-40(s0)
   1054c:	0100006f          	j	1055c <strtol+0x40>
   10550:	fd843783          	ld	a5,-40(s0)
   10554:	00178793          	addi	a5,a5,1
   10558:	fcf43c23          	sd	a5,-40(s0)
   1055c:	fd843783          	ld	a5,-40(s0)
   10560:	0007c783          	lbu	a5,0(a5)
   10564:	0007879b          	sext.w	a5,a5
   10568:	00078513          	mv	a0,a5
   1056c:	00000097          	auipc	ra,0x0
   10570:	f50080e7          	jalr	-176(ra) # 104bc <isspace>
   10574:	00050793          	mv	a5,a0
   10578:	fc079ce3          	bnez	a5,10550 <strtol+0x34>
   1057c:	fd843783          	ld	a5,-40(s0)
   10580:	0007c783          	lbu	a5,0(a5)
   10584:	00078713          	mv	a4,a5
   10588:	02d00793          	li	a5,45
   1058c:	00f71e63          	bne	a4,a5,105a8 <strtol+0x8c>
   10590:	00100793          	li	a5,1
   10594:	fef403a3          	sb	a5,-25(s0)
   10598:	fd843783          	ld	a5,-40(s0)
   1059c:	00178793          	addi	a5,a5,1
   105a0:	fcf43c23          	sd	a5,-40(s0)
   105a4:	0240006f          	j	105c8 <strtol+0xac>
   105a8:	fd843783          	ld	a5,-40(s0)
   105ac:	0007c783          	lbu	a5,0(a5)
   105b0:	00078713          	mv	a4,a5
   105b4:	02b00793          	li	a5,43
   105b8:	00f71863          	bne	a4,a5,105c8 <strtol+0xac>
   105bc:	fd843783          	ld	a5,-40(s0)
   105c0:	00178793          	addi	a5,a5,1
   105c4:	fcf43c23          	sd	a5,-40(s0)
   105c8:	fbc42783          	lw	a5,-68(s0)
   105cc:	0007879b          	sext.w	a5,a5
   105d0:	06079c63          	bnez	a5,10648 <strtol+0x12c>
   105d4:	fd843783          	ld	a5,-40(s0)
   105d8:	0007c783          	lbu	a5,0(a5)
   105dc:	00078713          	mv	a4,a5
   105e0:	03000793          	li	a5,48
   105e4:	04f71e63          	bne	a4,a5,10640 <strtol+0x124>
   105e8:	fd843783          	ld	a5,-40(s0)
   105ec:	00178793          	addi	a5,a5,1
   105f0:	fcf43c23          	sd	a5,-40(s0)
   105f4:	fd843783          	ld	a5,-40(s0)
   105f8:	0007c783          	lbu	a5,0(a5)
   105fc:	00078713          	mv	a4,a5
   10600:	07800793          	li	a5,120
   10604:	00f70c63          	beq	a4,a5,1061c <strtol+0x100>
   10608:	fd843783          	ld	a5,-40(s0)
   1060c:	0007c783          	lbu	a5,0(a5)
   10610:	00078713          	mv	a4,a5
   10614:	05800793          	li	a5,88
   10618:	00f71e63          	bne	a4,a5,10634 <strtol+0x118>
   1061c:	01000793          	li	a5,16
   10620:	faf42e23          	sw	a5,-68(s0)
   10624:	fd843783          	ld	a5,-40(s0)
   10628:	00178793          	addi	a5,a5,1
   1062c:	fcf43c23          	sd	a5,-40(s0)
   10630:	0180006f          	j	10648 <strtol+0x12c>
   10634:	00800793          	li	a5,8
   10638:	faf42e23          	sw	a5,-68(s0)
   1063c:	00c0006f          	j	10648 <strtol+0x12c>
   10640:	00a00793          	li	a5,10
   10644:	faf42e23          	sw	a5,-68(s0)
   10648:	fd843783          	ld	a5,-40(s0)
   1064c:	0007c783          	lbu	a5,0(a5)
   10650:	00078713          	mv	a4,a5
   10654:	02f00793          	li	a5,47
   10658:	02e7f863          	bgeu	a5,a4,10688 <strtol+0x16c>
   1065c:	fd843783          	ld	a5,-40(s0)
   10660:	0007c783          	lbu	a5,0(a5)
   10664:	00078713          	mv	a4,a5
   10668:	03900793          	li	a5,57
   1066c:	00e7ee63          	bltu	a5,a4,10688 <strtol+0x16c>
   10670:	fd843783          	ld	a5,-40(s0)
   10674:	0007c783          	lbu	a5,0(a5)
   10678:	0007879b          	sext.w	a5,a5
   1067c:	fd07879b          	addiw	a5,a5,-48
   10680:	fcf42a23          	sw	a5,-44(s0)
   10684:	0800006f          	j	10704 <strtol+0x1e8>
   10688:	fd843783          	ld	a5,-40(s0)
   1068c:	0007c783          	lbu	a5,0(a5)
   10690:	00078713          	mv	a4,a5
   10694:	06000793          	li	a5,96
   10698:	02e7f863          	bgeu	a5,a4,106c8 <strtol+0x1ac>
   1069c:	fd843783          	ld	a5,-40(s0)
   106a0:	0007c783          	lbu	a5,0(a5)
   106a4:	00078713          	mv	a4,a5
   106a8:	07a00793          	li	a5,122
   106ac:	00e7ee63          	bltu	a5,a4,106c8 <strtol+0x1ac>
   106b0:	fd843783          	ld	a5,-40(s0)
   106b4:	0007c783          	lbu	a5,0(a5)
   106b8:	0007879b          	sext.w	a5,a5
   106bc:	fa97879b          	addiw	a5,a5,-87
   106c0:	fcf42a23          	sw	a5,-44(s0)
   106c4:	0400006f          	j	10704 <strtol+0x1e8>
   106c8:	fd843783          	ld	a5,-40(s0)
   106cc:	0007c783          	lbu	a5,0(a5)
   106d0:	00078713          	mv	a4,a5
   106d4:	04000793          	li	a5,64
   106d8:	06e7f863          	bgeu	a5,a4,10748 <strtol+0x22c>
   106dc:	fd843783          	ld	a5,-40(s0)
   106e0:	0007c783          	lbu	a5,0(a5)
   106e4:	00078713          	mv	a4,a5
   106e8:	05a00793          	li	a5,90
   106ec:	04e7ee63          	bltu	a5,a4,10748 <strtol+0x22c>
   106f0:	fd843783          	ld	a5,-40(s0)
   106f4:	0007c783          	lbu	a5,0(a5)
   106f8:	0007879b          	sext.w	a5,a5
   106fc:	fc97879b          	addiw	a5,a5,-55
   10700:	fcf42a23          	sw	a5,-44(s0)
   10704:	fd442783          	lw	a5,-44(s0)
   10708:	00078713          	mv	a4,a5
   1070c:	fbc42783          	lw	a5,-68(s0)
   10710:	0007071b          	sext.w	a4,a4
   10714:	0007879b          	sext.w	a5,a5
   10718:	02f75663          	bge	a4,a5,10744 <strtol+0x228>
   1071c:	fbc42703          	lw	a4,-68(s0)
   10720:	fe843783          	ld	a5,-24(s0)
   10724:	02f70733          	mul	a4,a4,a5
   10728:	fd442783          	lw	a5,-44(s0)
   1072c:	00f707b3          	add	a5,a4,a5
   10730:	fef43423          	sd	a5,-24(s0)
   10734:	fd843783          	ld	a5,-40(s0)
   10738:	00178793          	addi	a5,a5,1
   1073c:	fcf43c23          	sd	a5,-40(s0)
   10740:	f09ff06f          	j	10648 <strtol+0x12c>
   10744:	00000013          	nop
   10748:	fc043783          	ld	a5,-64(s0)
   1074c:	00078863          	beqz	a5,1075c <strtol+0x240>
   10750:	fc043783          	ld	a5,-64(s0)
   10754:	fd843703          	ld	a4,-40(s0)
   10758:	00e7b023          	sd	a4,0(a5)
   1075c:	fe744783          	lbu	a5,-25(s0)
   10760:	0ff7f793          	zext.b	a5,a5
   10764:	00078863          	beqz	a5,10774 <strtol+0x258>
   10768:	fe843783          	ld	a5,-24(s0)
   1076c:	40f007b3          	neg	a5,a5
   10770:	0080006f          	j	10778 <strtol+0x25c>
   10774:	fe843783          	ld	a5,-24(s0)
   10778:	00078513          	mv	a0,a5
   1077c:	04813083          	ld	ra,72(sp)
   10780:	04013403          	ld	s0,64(sp)
   10784:	05010113          	addi	sp,sp,80
   10788:	00008067          	ret

000000000001078c <puts_wo_nl>:
   1078c:	fd010113          	addi	sp,sp,-48
   10790:	02113423          	sd	ra,40(sp)
   10794:	02813023          	sd	s0,32(sp)
   10798:	03010413          	addi	s0,sp,48
   1079c:	fca43c23          	sd	a0,-40(s0)
   107a0:	fcb43823          	sd	a1,-48(s0)
   107a4:	fd043783          	ld	a5,-48(s0)
   107a8:	00079863          	bnez	a5,107b8 <puts_wo_nl+0x2c>
   107ac:	00001797          	auipc	a5,0x1
   107b0:	d7c78793          	addi	a5,a5,-644 # 11528 <printf+0x208>
   107b4:	fcf43823          	sd	a5,-48(s0)
   107b8:	fd043783          	ld	a5,-48(s0)
   107bc:	fef43423          	sd	a5,-24(s0)
   107c0:	0240006f          	j	107e4 <puts_wo_nl+0x58>
   107c4:	fe843783          	ld	a5,-24(s0)
   107c8:	00178713          	addi	a4,a5,1
   107cc:	fee43423          	sd	a4,-24(s0)
   107d0:	0007c783          	lbu	a5,0(a5)
   107d4:	0007871b          	sext.w	a4,a5
   107d8:	fd843783          	ld	a5,-40(s0)
   107dc:	00070513          	mv	a0,a4
   107e0:	000780e7          	jalr	a5
   107e4:	fe843783          	ld	a5,-24(s0)
   107e8:	0007c783          	lbu	a5,0(a5)
   107ec:	fc079ce3          	bnez	a5,107c4 <puts_wo_nl+0x38>
   107f0:	fe843703          	ld	a4,-24(s0)
   107f4:	fd043783          	ld	a5,-48(s0)
   107f8:	40f707b3          	sub	a5,a4,a5
   107fc:	0007879b          	sext.w	a5,a5
   10800:	00078513          	mv	a0,a5
   10804:	02813083          	ld	ra,40(sp)
   10808:	02013403          	ld	s0,32(sp)
   1080c:	03010113          	addi	sp,sp,48
   10810:	00008067          	ret

0000000000010814 <print_dec_int>:
   10814:	f9010113          	addi	sp,sp,-112
   10818:	06113423          	sd	ra,104(sp)
   1081c:	06813023          	sd	s0,96(sp)
   10820:	07010413          	addi	s0,sp,112
   10824:	faa43423          	sd	a0,-88(s0)
   10828:	fab43023          	sd	a1,-96(s0)
   1082c:	00060793          	mv	a5,a2
   10830:	f8d43823          	sd	a3,-112(s0)
   10834:	f8f40fa3          	sb	a5,-97(s0)
   10838:	f9f44783          	lbu	a5,-97(s0)
   1083c:	0ff7f793          	zext.b	a5,a5
   10840:	02078863          	beqz	a5,10870 <print_dec_int+0x5c>
   10844:	fa043703          	ld	a4,-96(s0)
   10848:	fff00793          	li	a5,-1
   1084c:	03f79793          	slli	a5,a5,0x3f
   10850:	02f71063          	bne	a4,a5,10870 <print_dec_int+0x5c>
   10854:	00001597          	auipc	a1,0x1
   10858:	cdc58593          	addi	a1,a1,-804 # 11530 <printf+0x210>
   1085c:	fa843503          	ld	a0,-88(s0)
   10860:	00000097          	auipc	ra,0x0
   10864:	f2c080e7          	jalr	-212(ra) # 1078c <puts_wo_nl>
   10868:	00050793          	mv	a5,a0
   1086c:	2a00006f          	j	10b0c <print_dec_int+0x2f8>
   10870:	f9043783          	ld	a5,-112(s0)
   10874:	00c7a783          	lw	a5,12(a5)
   10878:	00079a63          	bnez	a5,1088c <print_dec_int+0x78>
   1087c:	fa043783          	ld	a5,-96(s0)
   10880:	00079663          	bnez	a5,1088c <print_dec_int+0x78>
   10884:	00000793          	li	a5,0
   10888:	2840006f          	j	10b0c <print_dec_int+0x2f8>
   1088c:	fe0407a3          	sb	zero,-17(s0)
   10890:	f9f44783          	lbu	a5,-97(s0)
   10894:	0ff7f793          	zext.b	a5,a5
   10898:	02078063          	beqz	a5,108b8 <print_dec_int+0xa4>
   1089c:	fa043783          	ld	a5,-96(s0)
   108a0:	0007dc63          	bgez	a5,108b8 <print_dec_int+0xa4>
   108a4:	00100793          	li	a5,1
   108a8:	fef407a3          	sb	a5,-17(s0)
   108ac:	fa043783          	ld	a5,-96(s0)
   108b0:	40f007b3          	neg	a5,a5
   108b4:	faf43023          	sd	a5,-96(s0)
   108b8:	fe042423          	sw	zero,-24(s0)
   108bc:	f9f44783          	lbu	a5,-97(s0)
   108c0:	0ff7f793          	zext.b	a5,a5
   108c4:	02078863          	beqz	a5,108f4 <print_dec_int+0xe0>
   108c8:	fef44783          	lbu	a5,-17(s0)
   108cc:	0ff7f793          	zext.b	a5,a5
   108d0:	00079e63          	bnez	a5,108ec <print_dec_int+0xd8>
   108d4:	f9043783          	ld	a5,-112(s0)
   108d8:	0057c783          	lbu	a5,5(a5)
   108dc:	00079863          	bnez	a5,108ec <print_dec_int+0xd8>
   108e0:	f9043783          	ld	a5,-112(s0)
   108e4:	0047c783          	lbu	a5,4(a5)
   108e8:	00078663          	beqz	a5,108f4 <print_dec_int+0xe0>
   108ec:	00100793          	li	a5,1
   108f0:	0080006f          	j	108f8 <print_dec_int+0xe4>
   108f4:	00000793          	li	a5,0
   108f8:	fcf40ba3          	sb	a5,-41(s0)
   108fc:	fd744783          	lbu	a5,-41(s0)
   10900:	0017f793          	andi	a5,a5,1
   10904:	fcf40ba3          	sb	a5,-41(s0)
   10908:	fa043703          	ld	a4,-96(s0)
   1090c:	00a00793          	li	a5,10
   10910:	02f777b3          	remu	a5,a4,a5
   10914:	0ff7f713          	zext.b	a4,a5
   10918:	fe842783          	lw	a5,-24(s0)
   1091c:	0017869b          	addiw	a3,a5,1
   10920:	fed42423          	sw	a3,-24(s0)
   10924:	0307071b          	addiw	a4,a4,48
   10928:	0ff77713          	zext.b	a4,a4
   1092c:	ff078793          	addi	a5,a5,-16
   10930:	008787b3          	add	a5,a5,s0
   10934:	fce78423          	sb	a4,-56(a5)
   10938:	fa043703          	ld	a4,-96(s0)
   1093c:	00a00793          	li	a5,10
   10940:	02f757b3          	divu	a5,a4,a5
   10944:	faf43023          	sd	a5,-96(s0)
   10948:	fa043783          	ld	a5,-96(s0)
   1094c:	fa079ee3          	bnez	a5,10908 <print_dec_int+0xf4>
   10950:	f9043783          	ld	a5,-112(s0)
   10954:	00c7a783          	lw	a5,12(a5)
   10958:	00078713          	mv	a4,a5
   1095c:	fff00793          	li	a5,-1
   10960:	02f71063          	bne	a4,a5,10980 <print_dec_int+0x16c>
   10964:	f9043783          	ld	a5,-112(s0)
   10968:	0037c783          	lbu	a5,3(a5)
   1096c:	00078a63          	beqz	a5,10980 <print_dec_int+0x16c>
   10970:	f9043783          	ld	a5,-112(s0)
   10974:	0087a703          	lw	a4,8(a5)
   10978:	f9043783          	ld	a5,-112(s0)
   1097c:	00e7a623          	sw	a4,12(a5)
   10980:	fe042223          	sw	zero,-28(s0)
   10984:	f9043783          	ld	a5,-112(s0)
   10988:	0087a703          	lw	a4,8(a5)
   1098c:	fe842783          	lw	a5,-24(s0)
   10990:	fcf42823          	sw	a5,-48(s0)
   10994:	f9043783          	ld	a5,-112(s0)
   10998:	00c7a783          	lw	a5,12(a5)
   1099c:	fcf42623          	sw	a5,-52(s0)
   109a0:	fd042783          	lw	a5,-48(s0)
   109a4:	00078593          	mv	a1,a5
   109a8:	fcc42783          	lw	a5,-52(s0)
   109ac:	00078613          	mv	a2,a5
   109b0:	0006069b          	sext.w	a3,a2
   109b4:	0005879b          	sext.w	a5,a1
   109b8:	00f6d463          	bge	a3,a5,109c0 <print_dec_int+0x1ac>
   109bc:	00058613          	mv	a2,a1
   109c0:	0006079b          	sext.w	a5,a2
   109c4:	40f707bb          	subw	a5,a4,a5
   109c8:	0007871b          	sext.w	a4,a5
   109cc:	fd744783          	lbu	a5,-41(s0)
   109d0:	0007879b          	sext.w	a5,a5
   109d4:	40f707bb          	subw	a5,a4,a5
   109d8:	fef42023          	sw	a5,-32(s0)
   109dc:	0280006f          	j	10a04 <print_dec_int+0x1f0>
   109e0:	fa843783          	ld	a5,-88(s0)
   109e4:	02000513          	li	a0,32
   109e8:	000780e7          	jalr	a5
   109ec:	fe442783          	lw	a5,-28(s0)
   109f0:	0017879b          	addiw	a5,a5,1
   109f4:	fef42223          	sw	a5,-28(s0)
   109f8:	fe042783          	lw	a5,-32(s0)
   109fc:	fff7879b          	addiw	a5,a5,-1
   10a00:	fef42023          	sw	a5,-32(s0)
   10a04:	fe042783          	lw	a5,-32(s0)
   10a08:	0007879b          	sext.w	a5,a5
   10a0c:	fcf04ae3          	bgtz	a5,109e0 <print_dec_int+0x1cc>
   10a10:	fd744783          	lbu	a5,-41(s0)
   10a14:	0ff7f793          	zext.b	a5,a5
   10a18:	04078463          	beqz	a5,10a60 <print_dec_int+0x24c>
   10a1c:	fef44783          	lbu	a5,-17(s0)
   10a20:	0ff7f793          	zext.b	a5,a5
   10a24:	00078663          	beqz	a5,10a30 <print_dec_int+0x21c>
   10a28:	02d00793          	li	a5,45
   10a2c:	01c0006f          	j	10a48 <print_dec_int+0x234>
   10a30:	f9043783          	ld	a5,-112(s0)
   10a34:	0057c783          	lbu	a5,5(a5)
   10a38:	00078663          	beqz	a5,10a44 <print_dec_int+0x230>
   10a3c:	02b00793          	li	a5,43
   10a40:	0080006f          	j	10a48 <print_dec_int+0x234>
   10a44:	02000793          	li	a5,32
   10a48:	fa843703          	ld	a4,-88(s0)
   10a4c:	00078513          	mv	a0,a5
   10a50:	000700e7          	jalr	a4
   10a54:	fe442783          	lw	a5,-28(s0)
   10a58:	0017879b          	addiw	a5,a5,1
   10a5c:	fef42223          	sw	a5,-28(s0)
   10a60:	fe842783          	lw	a5,-24(s0)
   10a64:	fcf42e23          	sw	a5,-36(s0)
   10a68:	0280006f          	j	10a90 <print_dec_int+0x27c>
   10a6c:	fa843783          	ld	a5,-88(s0)
   10a70:	03000513          	li	a0,48
   10a74:	000780e7          	jalr	a5
   10a78:	fe442783          	lw	a5,-28(s0)
   10a7c:	0017879b          	addiw	a5,a5,1
   10a80:	fef42223          	sw	a5,-28(s0)
   10a84:	fdc42783          	lw	a5,-36(s0)
   10a88:	0017879b          	addiw	a5,a5,1
   10a8c:	fcf42e23          	sw	a5,-36(s0)
   10a90:	f9043783          	ld	a5,-112(s0)
   10a94:	00c7a703          	lw	a4,12(a5)
   10a98:	fd744783          	lbu	a5,-41(s0)
   10a9c:	0007879b          	sext.w	a5,a5
   10aa0:	40f707bb          	subw	a5,a4,a5
   10aa4:	0007871b          	sext.w	a4,a5
   10aa8:	fdc42783          	lw	a5,-36(s0)
   10aac:	0007879b          	sext.w	a5,a5
   10ab0:	fae7cee3          	blt	a5,a4,10a6c <print_dec_int+0x258>
   10ab4:	fe842783          	lw	a5,-24(s0)
   10ab8:	fff7879b          	addiw	a5,a5,-1
   10abc:	fcf42c23          	sw	a5,-40(s0)
   10ac0:	03c0006f          	j	10afc <print_dec_int+0x2e8>
   10ac4:	fd842783          	lw	a5,-40(s0)
   10ac8:	ff078793          	addi	a5,a5,-16
   10acc:	008787b3          	add	a5,a5,s0
   10ad0:	fc87c783          	lbu	a5,-56(a5)
   10ad4:	0007871b          	sext.w	a4,a5
   10ad8:	fa843783          	ld	a5,-88(s0)
   10adc:	00070513          	mv	a0,a4
   10ae0:	000780e7          	jalr	a5
   10ae4:	fe442783          	lw	a5,-28(s0)
   10ae8:	0017879b          	addiw	a5,a5,1
   10aec:	fef42223          	sw	a5,-28(s0)
   10af0:	fd842783          	lw	a5,-40(s0)
   10af4:	fff7879b          	addiw	a5,a5,-1
   10af8:	fcf42c23          	sw	a5,-40(s0)
   10afc:	fd842783          	lw	a5,-40(s0)
   10b00:	0007879b          	sext.w	a5,a5
   10b04:	fc07d0e3          	bgez	a5,10ac4 <print_dec_int+0x2b0>
   10b08:	fe442783          	lw	a5,-28(s0)
   10b0c:	00078513          	mv	a0,a5
   10b10:	06813083          	ld	ra,104(sp)
   10b14:	06013403          	ld	s0,96(sp)
   10b18:	07010113          	addi	sp,sp,112
   10b1c:	00008067          	ret

0000000000010b20 <vprintfmt>:
   10b20:	f4010113          	addi	sp,sp,-192
   10b24:	0a113c23          	sd	ra,184(sp)
   10b28:	0a813823          	sd	s0,176(sp)
   10b2c:	0c010413          	addi	s0,sp,192
   10b30:	f4a43c23          	sd	a0,-168(s0)
   10b34:	f4b43823          	sd	a1,-176(s0)
   10b38:	f4c43423          	sd	a2,-184(s0)
   10b3c:	f8043023          	sd	zero,-128(s0)
   10b40:	f8043423          	sd	zero,-120(s0)
   10b44:	fe042623          	sw	zero,-20(s0)
   10b48:	7b40006f          	j	112fc <vprintfmt+0x7dc>
   10b4c:	f8044783          	lbu	a5,-128(s0)
   10b50:	74078663          	beqz	a5,1129c <vprintfmt+0x77c>
   10b54:	f5043783          	ld	a5,-176(s0)
   10b58:	0007c783          	lbu	a5,0(a5)
   10b5c:	00078713          	mv	a4,a5
   10b60:	02300793          	li	a5,35
   10b64:	00f71863          	bne	a4,a5,10b74 <vprintfmt+0x54>
   10b68:	00100793          	li	a5,1
   10b6c:	f8f40123          	sb	a5,-126(s0)
   10b70:	7800006f          	j	112f0 <vprintfmt+0x7d0>
   10b74:	f5043783          	ld	a5,-176(s0)
   10b78:	0007c783          	lbu	a5,0(a5)
   10b7c:	00078713          	mv	a4,a5
   10b80:	03000793          	li	a5,48
   10b84:	00f71863          	bne	a4,a5,10b94 <vprintfmt+0x74>
   10b88:	00100793          	li	a5,1
   10b8c:	f8f401a3          	sb	a5,-125(s0)
   10b90:	7600006f          	j	112f0 <vprintfmt+0x7d0>
   10b94:	f5043783          	ld	a5,-176(s0)
   10b98:	0007c783          	lbu	a5,0(a5)
   10b9c:	00078713          	mv	a4,a5
   10ba0:	06c00793          	li	a5,108
   10ba4:	04f70063          	beq	a4,a5,10be4 <vprintfmt+0xc4>
   10ba8:	f5043783          	ld	a5,-176(s0)
   10bac:	0007c783          	lbu	a5,0(a5)
   10bb0:	00078713          	mv	a4,a5
   10bb4:	07a00793          	li	a5,122
   10bb8:	02f70663          	beq	a4,a5,10be4 <vprintfmt+0xc4>
   10bbc:	f5043783          	ld	a5,-176(s0)
   10bc0:	0007c783          	lbu	a5,0(a5)
   10bc4:	00078713          	mv	a4,a5
   10bc8:	07400793          	li	a5,116
   10bcc:	00f70c63          	beq	a4,a5,10be4 <vprintfmt+0xc4>
   10bd0:	f5043783          	ld	a5,-176(s0)
   10bd4:	0007c783          	lbu	a5,0(a5)
   10bd8:	00078713          	mv	a4,a5
   10bdc:	06a00793          	li	a5,106
   10be0:	00f71863          	bne	a4,a5,10bf0 <vprintfmt+0xd0>
   10be4:	00100793          	li	a5,1
   10be8:	f8f400a3          	sb	a5,-127(s0)
   10bec:	7040006f          	j	112f0 <vprintfmt+0x7d0>
   10bf0:	f5043783          	ld	a5,-176(s0)
   10bf4:	0007c783          	lbu	a5,0(a5)
   10bf8:	00078713          	mv	a4,a5
   10bfc:	02b00793          	li	a5,43
   10c00:	00f71863          	bne	a4,a5,10c10 <vprintfmt+0xf0>
   10c04:	00100793          	li	a5,1
   10c08:	f8f402a3          	sb	a5,-123(s0)
   10c0c:	6e40006f          	j	112f0 <vprintfmt+0x7d0>
   10c10:	f5043783          	ld	a5,-176(s0)
   10c14:	0007c783          	lbu	a5,0(a5)
   10c18:	00078713          	mv	a4,a5
   10c1c:	02000793          	li	a5,32
   10c20:	00f71863          	bne	a4,a5,10c30 <vprintfmt+0x110>
   10c24:	00100793          	li	a5,1
   10c28:	f8f40223          	sb	a5,-124(s0)
   10c2c:	6c40006f          	j	112f0 <vprintfmt+0x7d0>
   10c30:	f5043783          	ld	a5,-176(s0)
   10c34:	0007c783          	lbu	a5,0(a5)
   10c38:	00078713          	mv	a4,a5
   10c3c:	02a00793          	li	a5,42
   10c40:	00f71e63          	bne	a4,a5,10c5c <vprintfmt+0x13c>
   10c44:	f4843783          	ld	a5,-184(s0)
   10c48:	00878713          	addi	a4,a5,8
   10c4c:	f4e43423          	sd	a4,-184(s0)
   10c50:	0007a783          	lw	a5,0(a5)
   10c54:	f8f42423          	sw	a5,-120(s0)
   10c58:	6980006f          	j	112f0 <vprintfmt+0x7d0>
   10c5c:	f5043783          	ld	a5,-176(s0)
   10c60:	0007c783          	lbu	a5,0(a5)
   10c64:	00078713          	mv	a4,a5
   10c68:	03000793          	li	a5,48
   10c6c:	04e7f863          	bgeu	a5,a4,10cbc <vprintfmt+0x19c>
   10c70:	f5043783          	ld	a5,-176(s0)
   10c74:	0007c783          	lbu	a5,0(a5)
   10c78:	00078713          	mv	a4,a5
   10c7c:	03900793          	li	a5,57
   10c80:	02e7ee63          	bltu	a5,a4,10cbc <vprintfmt+0x19c>
   10c84:	f5043783          	ld	a5,-176(s0)
   10c88:	f5040713          	addi	a4,s0,-176
   10c8c:	00a00613          	li	a2,10
   10c90:	00070593          	mv	a1,a4
   10c94:	00078513          	mv	a0,a5
   10c98:	00000097          	auipc	ra,0x0
   10c9c:	884080e7          	jalr	-1916(ra) # 1051c <strtol>
   10ca0:	00050793          	mv	a5,a0
   10ca4:	0007879b          	sext.w	a5,a5
   10ca8:	f8f42423          	sw	a5,-120(s0)
   10cac:	f5043783          	ld	a5,-176(s0)
   10cb0:	fff78793          	addi	a5,a5,-1
   10cb4:	f4f43823          	sd	a5,-176(s0)
   10cb8:	6380006f          	j	112f0 <vprintfmt+0x7d0>
   10cbc:	f5043783          	ld	a5,-176(s0)
   10cc0:	0007c783          	lbu	a5,0(a5)
   10cc4:	00078713          	mv	a4,a5
   10cc8:	02e00793          	li	a5,46
   10ccc:	06f71a63          	bne	a4,a5,10d40 <vprintfmt+0x220>
   10cd0:	f5043783          	ld	a5,-176(s0)
   10cd4:	00178793          	addi	a5,a5,1
   10cd8:	f4f43823          	sd	a5,-176(s0)
   10cdc:	f5043783          	ld	a5,-176(s0)
   10ce0:	0007c783          	lbu	a5,0(a5)
   10ce4:	00078713          	mv	a4,a5
   10ce8:	02a00793          	li	a5,42
   10cec:	00f71e63          	bne	a4,a5,10d08 <vprintfmt+0x1e8>
   10cf0:	f4843783          	ld	a5,-184(s0)
   10cf4:	00878713          	addi	a4,a5,8
   10cf8:	f4e43423          	sd	a4,-184(s0)
   10cfc:	0007a783          	lw	a5,0(a5)
   10d00:	f8f42623          	sw	a5,-116(s0)
   10d04:	5ec0006f          	j	112f0 <vprintfmt+0x7d0>
   10d08:	f5043783          	ld	a5,-176(s0)
   10d0c:	f5040713          	addi	a4,s0,-176
   10d10:	00a00613          	li	a2,10
   10d14:	00070593          	mv	a1,a4
   10d18:	00078513          	mv	a0,a5
   10d1c:	00000097          	auipc	ra,0x0
   10d20:	800080e7          	jalr	-2048(ra) # 1051c <strtol>
   10d24:	00050793          	mv	a5,a0
   10d28:	0007879b          	sext.w	a5,a5
   10d2c:	f8f42623          	sw	a5,-116(s0)
   10d30:	f5043783          	ld	a5,-176(s0)
   10d34:	fff78793          	addi	a5,a5,-1
   10d38:	f4f43823          	sd	a5,-176(s0)
   10d3c:	5b40006f          	j	112f0 <vprintfmt+0x7d0>
   10d40:	f5043783          	ld	a5,-176(s0)
   10d44:	0007c783          	lbu	a5,0(a5)
   10d48:	00078713          	mv	a4,a5
   10d4c:	07800793          	li	a5,120
   10d50:	02f70663          	beq	a4,a5,10d7c <vprintfmt+0x25c>
   10d54:	f5043783          	ld	a5,-176(s0)
   10d58:	0007c783          	lbu	a5,0(a5)
   10d5c:	00078713          	mv	a4,a5
   10d60:	05800793          	li	a5,88
   10d64:	00f70c63          	beq	a4,a5,10d7c <vprintfmt+0x25c>
   10d68:	f5043783          	ld	a5,-176(s0)
   10d6c:	0007c783          	lbu	a5,0(a5)
   10d70:	00078713          	mv	a4,a5
   10d74:	07000793          	li	a5,112
   10d78:	30f71263          	bne	a4,a5,1107c <vprintfmt+0x55c>
   10d7c:	f5043783          	ld	a5,-176(s0)
   10d80:	0007c783          	lbu	a5,0(a5)
   10d84:	00078713          	mv	a4,a5
   10d88:	07000793          	li	a5,112
   10d8c:	00f70663          	beq	a4,a5,10d98 <vprintfmt+0x278>
   10d90:	f8144783          	lbu	a5,-127(s0)
   10d94:	00078663          	beqz	a5,10da0 <vprintfmt+0x280>
   10d98:	00100793          	li	a5,1
   10d9c:	0080006f          	j	10da4 <vprintfmt+0x284>
   10da0:	00000793          	li	a5,0
   10da4:	faf403a3          	sb	a5,-89(s0)
   10da8:	fa744783          	lbu	a5,-89(s0)
   10dac:	0017f793          	andi	a5,a5,1
   10db0:	faf403a3          	sb	a5,-89(s0)
   10db4:	fa744783          	lbu	a5,-89(s0)
   10db8:	0ff7f793          	zext.b	a5,a5
   10dbc:	00078c63          	beqz	a5,10dd4 <vprintfmt+0x2b4>
   10dc0:	f4843783          	ld	a5,-184(s0)
   10dc4:	00878713          	addi	a4,a5,8
   10dc8:	f4e43423          	sd	a4,-184(s0)
   10dcc:	0007b783          	ld	a5,0(a5)
   10dd0:	01c0006f          	j	10dec <vprintfmt+0x2cc>
   10dd4:	f4843783          	ld	a5,-184(s0)
   10dd8:	00878713          	addi	a4,a5,8
   10ddc:	f4e43423          	sd	a4,-184(s0)
   10de0:	0007a783          	lw	a5,0(a5)
   10de4:	02079793          	slli	a5,a5,0x20
   10de8:	0207d793          	srli	a5,a5,0x20
   10dec:	fef43023          	sd	a5,-32(s0)
   10df0:	f8c42783          	lw	a5,-116(s0)
   10df4:	02079463          	bnez	a5,10e1c <vprintfmt+0x2fc>
   10df8:	fe043783          	ld	a5,-32(s0)
   10dfc:	02079063          	bnez	a5,10e1c <vprintfmt+0x2fc>
   10e00:	f5043783          	ld	a5,-176(s0)
   10e04:	0007c783          	lbu	a5,0(a5)
   10e08:	00078713          	mv	a4,a5
   10e0c:	07000793          	li	a5,112
   10e10:	00f70663          	beq	a4,a5,10e1c <vprintfmt+0x2fc>
   10e14:	f8040023          	sb	zero,-128(s0)
   10e18:	4d80006f          	j	112f0 <vprintfmt+0x7d0>
   10e1c:	f5043783          	ld	a5,-176(s0)
   10e20:	0007c783          	lbu	a5,0(a5)
   10e24:	00078713          	mv	a4,a5
   10e28:	07000793          	li	a5,112
   10e2c:	00f70a63          	beq	a4,a5,10e40 <vprintfmt+0x320>
   10e30:	f8244783          	lbu	a5,-126(s0)
   10e34:	00078a63          	beqz	a5,10e48 <vprintfmt+0x328>
   10e38:	fe043783          	ld	a5,-32(s0)
   10e3c:	00078663          	beqz	a5,10e48 <vprintfmt+0x328>
   10e40:	00100793          	li	a5,1
   10e44:	0080006f          	j	10e4c <vprintfmt+0x32c>
   10e48:	00000793          	li	a5,0
   10e4c:	faf40323          	sb	a5,-90(s0)
   10e50:	fa644783          	lbu	a5,-90(s0)
   10e54:	0017f793          	andi	a5,a5,1
   10e58:	faf40323          	sb	a5,-90(s0)
   10e5c:	fc042e23          	sw	zero,-36(s0)
   10e60:	f5043783          	ld	a5,-176(s0)
   10e64:	0007c783          	lbu	a5,0(a5)
   10e68:	00078713          	mv	a4,a5
   10e6c:	05800793          	li	a5,88
   10e70:	00f71863          	bne	a4,a5,10e80 <vprintfmt+0x360>
   10e74:	00000797          	auipc	a5,0x0
   10e78:	6d478793          	addi	a5,a5,1748 # 11548 <upperxdigits.1>
   10e7c:	00c0006f          	j	10e88 <vprintfmt+0x368>
   10e80:	00000797          	auipc	a5,0x0
   10e84:	6e078793          	addi	a5,a5,1760 # 11560 <lowerxdigits.0>
   10e88:	f8f43c23          	sd	a5,-104(s0)
   10e8c:	fe043783          	ld	a5,-32(s0)
   10e90:	00f7f793          	andi	a5,a5,15
   10e94:	f9843703          	ld	a4,-104(s0)
   10e98:	00f70733          	add	a4,a4,a5
   10e9c:	fdc42783          	lw	a5,-36(s0)
   10ea0:	0017869b          	addiw	a3,a5,1
   10ea4:	fcd42e23          	sw	a3,-36(s0)
   10ea8:	00074703          	lbu	a4,0(a4)
   10eac:	ff078793          	addi	a5,a5,-16
   10eb0:	008787b3          	add	a5,a5,s0
   10eb4:	f8e78023          	sb	a4,-128(a5)
   10eb8:	fe043783          	ld	a5,-32(s0)
   10ebc:	0047d793          	srli	a5,a5,0x4
   10ec0:	fef43023          	sd	a5,-32(s0)
   10ec4:	fe043783          	ld	a5,-32(s0)
   10ec8:	fc0792e3          	bnez	a5,10e8c <vprintfmt+0x36c>
   10ecc:	f8c42783          	lw	a5,-116(s0)
   10ed0:	00078713          	mv	a4,a5
   10ed4:	fff00793          	li	a5,-1
   10ed8:	02f71663          	bne	a4,a5,10f04 <vprintfmt+0x3e4>
   10edc:	f8344783          	lbu	a5,-125(s0)
   10ee0:	02078263          	beqz	a5,10f04 <vprintfmt+0x3e4>
   10ee4:	f8842703          	lw	a4,-120(s0)
   10ee8:	fa644783          	lbu	a5,-90(s0)
   10eec:	0007879b          	sext.w	a5,a5
   10ef0:	0017979b          	slliw	a5,a5,0x1
   10ef4:	0007879b          	sext.w	a5,a5
   10ef8:	40f707bb          	subw	a5,a4,a5
   10efc:	0007879b          	sext.w	a5,a5
   10f00:	f8f42623          	sw	a5,-116(s0)
   10f04:	f8842703          	lw	a4,-120(s0)
   10f08:	fa644783          	lbu	a5,-90(s0)
   10f0c:	0007879b          	sext.w	a5,a5
   10f10:	0017979b          	slliw	a5,a5,0x1
   10f14:	0007879b          	sext.w	a5,a5
   10f18:	40f707bb          	subw	a5,a4,a5
   10f1c:	0007871b          	sext.w	a4,a5
   10f20:	fdc42783          	lw	a5,-36(s0)
   10f24:	f8f42a23          	sw	a5,-108(s0)
   10f28:	f8c42783          	lw	a5,-116(s0)
   10f2c:	f8f42823          	sw	a5,-112(s0)
   10f30:	f9442783          	lw	a5,-108(s0)
   10f34:	00078593          	mv	a1,a5
   10f38:	f9042783          	lw	a5,-112(s0)
   10f3c:	00078613          	mv	a2,a5
   10f40:	0006069b          	sext.w	a3,a2
   10f44:	0005879b          	sext.w	a5,a1
   10f48:	00f6d463          	bge	a3,a5,10f50 <vprintfmt+0x430>
   10f4c:	00058613          	mv	a2,a1
   10f50:	0006079b          	sext.w	a5,a2
   10f54:	40f707bb          	subw	a5,a4,a5
   10f58:	fcf42c23          	sw	a5,-40(s0)
   10f5c:	0280006f          	j	10f84 <vprintfmt+0x464>
   10f60:	f5843783          	ld	a5,-168(s0)
   10f64:	02000513          	li	a0,32
   10f68:	000780e7          	jalr	a5
   10f6c:	fec42783          	lw	a5,-20(s0)
   10f70:	0017879b          	addiw	a5,a5,1
   10f74:	fef42623          	sw	a5,-20(s0)
   10f78:	fd842783          	lw	a5,-40(s0)
   10f7c:	fff7879b          	addiw	a5,a5,-1
   10f80:	fcf42c23          	sw	a5,-40(s0)
   10f84:	fd842783          	lw	a5,-40(s0)
   10f88:	0007879b          	sext.w	a5,a5
   10f8c:	fcf04ae3          	bgtz	a5,10f60 <vprintfmt+0x440>
   10f90:	fa644783          	lbu	a5,-90(s0)
   10f94:	0ff7f793          	zext.b	a5,a5
   10f98:	04078463          	beqz	a5,10fe0 <vprintfmt+0x4c0>
   10f9c:	f5843783          	ld	a5,-168(s0)
   10fa0:	03000513          	li	a0,48
   10fa4:	000780e7          	jalr	a5
   10fa8:	f5043783          	ld	a5,-176(s0)
   10fac:	0007c783          	lbu	a5,0(a5)
   10fb0:	00078713          	mv	a4,a5
   10fb4:	05800793          	li	a5,88
   10fb8:	00f71663          	bne	a4,a5,10fc4 <vprintfmt+0x4a4>
   10fbc:	05800793          	li	a5,88
   10fc0:	0080006f          	j	10fc8 <vprintfmt+0x4a8>
   10fc4:	07800793          	li	a5,120
   10fc8:	f5843703          	ld	a4,-168(s0)
   10fcc:	00078513          	mv	a0,a5
   10fd0:	000700e7          	jalr	a4
   10fd4:	fec42783          	lw	a5,-20(s0)
   10fd8:	0027879b          	addiw	a5,a5,2
   10fdc:	fef42623          	sw	a5,-20(s0)
   10fe0:	fdc42783          	lw	a5,-36(s0)
   10fe4:	fcf42a23          	sw	a5,-44(s0)
   10fe8:	0280006f          	j	11010 <vprintfmt+0x4f0>
   10fec:	f5843783          	ld	a5,-168(s0)
   10ff0:	03000513          	li	a0,48
   10ff4:	000780e7          	jalr	a5
   10ff8:	fec42783          	lw	a5,-20(s0)
   10ffc:	0017879b          	addiw	a5,a5,1
   11000:	fef42623          	sw	a5,-20(s0)
   11004:	fd442783          	lw	a5,-44(s0)
   11008:	0017879b          	addiw	a5,a5,1
   1100c:	fcf42a23          	sw	a5,-44(s0)
   11010:	f8c42703          	lw	a4,-116(s0)
   11014:	fd442783          	lw	a5,-44(s0)
   11018:	0007879b          	sext.w	a5,a5
   1101c:	fce7c8e3          	blt	a5,a4,10fec <vprintfmt+0x4cc>
   11020:	fdc42783          	lw	a5,-36(s0)
   11024:	fff7879b          	addiw	a5,a5,-1
   11028:	fcf42823          	sw	a5,-48(s0)
   1102c:	03c0006f          	j	11068 <vprintfmt+0x548>
   11030:	fd042783          	lw	a5,-48(s0)
   11034:	ff078793          	addi	a5,a5,-16
   11038:	008787b3          	add	a5,a5,s0
   1103c:	f807c783          	lbu	a5,-128(a5)
   11040:	0007871b          	sext.w	a4,a5
   11044:	f5843783          	ld	a5,-168(s0)
   11048:	00070513          	mv	a0,a4
   1104c:	000780e7          	jalr	a5
   11050:	fec42783          	lw	a5,-20(s0)
   11054:	0017879b          	addiw	a5,a5,1
   11058:	fef42623          	sw	a5,-20(s0)
   1105c:	fd042783          	lw	a5,-48(s0)
   11060:	fff7879b          	addiw	a5,a5,-1
   11064:	fcf42823          	sw	a5,-48(s0)
   11068:	fd042783          	lw	a5,-48(s0)
   1106c:	0007879b          	sext.w	a5,a5
   11070:	fc07d0e3          	bgez	a5,11030 <vprintfmt+0x510>
   11074:	f8040023          	sb	zero,-128(s0)
   11078:	2780006f          	j	112f0 <vprintfmt+0x7d0>
   1107c:	f5043783          	ld	a5,-176(s0)
   11080:	0007c783          	lbu	a5,0(a5)
   11084:	00078713          	mv	a4,a5
   11088:	06400793          	li	a5,100
   1108c:	02f70663          	beq	a4,a5,110b8 <vprintfmt+0x598>
   11090:	f5043783          	ld	a5,-176(s0)
   11094:	0007c783          	lbu	a5,0(a5)
   11098:	00078713          	mv	a4,a5
   1109c:	06900793          	li	a5,105
   110a0:	00f70c63          	beq	a4,a5,110b8 <vprintfmt+0x598>
   110a4:	f5043783          	ld	a5,-176(s0)
   110a8:	0007c783          	lbu	a5,0(a5)
   110ac:	00078713          	mv	a4,a5
   110b0:	07500793          	li	a5,117
   110b4:	08f71263          	bne	a4,a5,11138 <vprintfmt+0x618>
   110b8:	f8144783          	lbu	a5,-127(s0)
   110bc:	00078c63          	beqz	a5,110d4 <vprintfmt+0x5b4>
   110c0:	f4843783          	ld	a5,-184(s0)
   110c4:	00878713          	addi	a4,a5,8
   110c8:	f4e43423          	sd	a4,-184(s0)
   110cc:	0007b783          	ld	a5,0(a5)
   110d0:	0140006f          	j	110e4 <vprintfmt+0x5c4>
   110d4:	f4843783          	ld	a5,-184(s0)
   110d8:	00878713          	addi	a4,a5,8
   110dc:	f4e43423          	sd	a4,-184(s0)
   110e0:	0007a783          	lw	a5,0(a5)
   110e4:	faf43423          	sd	a5,-88(s0)
   110e8:	fa843583          	ld	a1,-88(s0)
   110ec:	f5043783          	ld	a5,-176(s0)
   110f0:	0007c783          	lbu	a5,0(a5)
   110f4:	0007871b          	sext.w	a4,a5
   110f8:	07500793          	li	a5,117
   110fc:	40f707b3          	sub	a5,a4,a5
   11100:	00f037b3          	snez	a5,a5
   11104:	0ff7f793          	zext.b	a5,a5
   11108:	f8040713          	addi	a4,s0,-128
   1110c:	00070693          	mv	a3,a4
   11110:	00078613          	mv	a2,a5
   11114:	f5843503          	ld	a0,-168(s0)
   11118:	fffff097          	auipc	ra,0xfffff
   1111c:	6fc080e7          	jalr	1788(ra) # 10814 <print_dec_int>
   11120:	00050793          	mv	a5,a0
   11124:	fec42703          	lw	a4,-20(s0)
   11128:	00f707bb          	addw	a5,a4,a5
   1112c:	fef42623          	sw	a5,-20(s0)
   11130:	f8040023          	sb	zero,-128(s0)
   11134:	1bc0006f          	j	112f0 <vprintfmt+0x7d0>
   11138:	f5043783          	ld	a5,-176(s0)
   1113c:	0007c783          	lbu	a5,0(a5)
   11140:	00078713          	mv	a4,a5
   11144:	06e00793          	li	a5,110
   11148:	04f71c63          	bne	a4,a5,111a0 <vprintfmt+0x680>
   1114c:	f8144783          	lbu	a5,-127(s0)
   11150:	02078463          	beqz	a5,11178 <vprintfmt+0x658>
   11154:	f4843783          	ld	a5,-184(s0)
   11158:	00878713          	addi	a4,a5,8
   1115c:	f4e43423          	sd	a4,-184(s0)
   11160:	0007b783          	ld	a5,0(a5)
   11164:	faf43823          	sd	a5,-80(s0)
   11168:	fec42703          	lw	a4,-20(s0)
   1116c:	fb043783          	ld	a5,-80(s0)
   11170:	00e7b023          	sd	a4,0(a5)
   11174:	0240006f          	j	11198 <vprintfmt+0x678>
   11178:	f4843783          	ld	a5,-184(s0)
   1117c:	00878713          	addi	a4,a5,8
   11180:	f4e43423          	sd	a4,-184(s0)
   11184:	0007b783          	ld	a5,0(a5)
   11188:	faf43c23          	sd	a5,-72(s0)
   1118c:	fb843783          	ld	a5,-72(s0)
   11190:	fec42703          	lw	a4,-20(s0)
   11194:	00e7a023          	sw	a4,0(a5)
   11198:	f8040023          	sb	zero,-128(s0)
   1119c:	1540006f          	j	112f0 <vprintfmt+0x7d0>
   111a0:	f5043783          	ld	a5,-176(s0)
   111a4:	0007c783          	lbu	a5,0(a5)
   111a8:	00078713          	mv	a4,a5
   111ac:	07300793          	li	a5,115
   111b0:	04f71063          	bne	a4,a5,111f0 <vprintfmt+0x6d0>
   111b4:	f4843783          	ld	a5,-184(s0)
   111b8:	00878713          	addi	a4,a5,8
   111bc:	f4e43423          	sd	a4,-184(s0)
   111c0:	0007b783          	ld	a5,0(a5)
   111c4:	fcf43023          	sd	a5,-64(s0)
   111c8:	fc043583          	ld	a1,-64(s0)
   111cc:	f5843503          	ld	a0,-168(s0)
   111d0:	fffff097          	auipc	ra,0xfffff
   111d4:	5bc080e7          	jalr	1468(ra) # 1078c <puts_wo_nl>
   111d8:	00050793          	mv	a5,a0
   111dc:	fec42703          	lw	a4,-20(s0)
   111e0:	00f707bb          	addw	a5,a4,a5
   111e4:	fef42623          	sw	a5,-20(s0)
   111e8:	f8040023          	sb	zero,-128(s0)
   111ec:	1040006f          	j	112f0 <vprintfmt+0x7d0>
   111f0:	f5043783          	ld	a5,-176(s0)
   111f4:	0007c783          	lbu	a5,0(a5)
   111f8:	00078713          	mv	a4,a5
   111fc:	06300793          	li	a5,99
   11200:	02f71e63          	bne	a4,a5,1123c <vprintfmt+0x71c>
   11204:	f4843783          	ld	a5,-184(s0)
   11208:	00878713          	addi	a4,a5,8
   1120c:	f4e43423          	sd	a4,-184(s0)
   11210:	0007a783          	lw	a5,0(a5)
   11214:	fcf42623          	sw	a5,-52(s0)
   11218:	fcc42703          	lw	a4,-52(s0)
   1121c:	f5843783          	ld	a5,-168(s0)
   11220:	00070513          	mv	a0,a4
   11224:	000780e7          	jalr	a5
   11228:	fec42783          	lw	a5,-20(s0)
   1122c:	0017879b          	addiw	a5,a5,1
   11230:	fef42623          	sw	a5,-20(s0)
   11234:	f8040023          	sb	zero,-128(s0)
   11238:	0b80006f          	j	112f0 <vprintfmt+0x7d0>
   1123c:	f5043783          	ld	a5,-176(s0)
   11240:	0007c783          	lbu	a5,0(a5)
   11244:	00078713          	mv	a4,a5
   11248:	02500793          	li	a5,37
   1124c:	02f71263          	bne	a4,a5,11270 <vprintfmt+0x750>
   11250:	f5843783          	ld	a5,-168(s0)
   11254:	02500513          	li	a0,37
   11258:	000780e7          	jalr	a5
   1125c:	fec42783          	lw	a5,-20(s0)
   11260:	0017879b          	addiw	a5,a5,1
   11264:	fef42623          	sw	a5,-20(s0)
   11268:	f8040023          	sb	zero,-128(s0)
   1126c:	0840006f          	j	112f0 <vprintfmt+0x7d0>
   11270:	f5043783          	ld	a5,-176(s0)
   11274:	0007c783          	lbu	a5,0(a5)
   11278:	0007871b          	sext.w	a4,a5
   1127c:	f5843783          	ld	a5,-168(s0)
   11280:	00070513          	mv	a0,a4
   11284:	000780e7          	jalr	a5
   11288:	fec42783          	lw	a5,-20(s0)
   1128c:	0017879b          	addiw	a5,a5,1
   11290:	fef42623          	sw	a5,-20(s0)
   11294:	f8040023          	sb	zero,-128(s0)
   11298:	0580006f          	j	112f0 <vprintfmt+0x7d0>
   1129c:	f5043783          	ld	a5,-176(s0)
   112a0:	0007c783          	lbu	a5,0(a5)
   112a4:	00078713          	mv	a4,a5
   112a8:	02500793          	li	a5,37
   112ac:	02f71063          	bne	a4,a5,112cc <vprintfmt+0x7ac>
   112b0:	f8043023          	sd	zero,-128(s0)
   112b4:	f8043423          	sd	zero,-120(s0)
   112b8:	00100793          	li	a5,1
   112bc:	f8f40023          	sb	a5,-128(s0)
   112c0:	fff00793          	li	a5,-1
   112c4:	f8f42623          	sw	a5,-116(s0)
   112c8:	0280006f          	j	112f0 <vprintfmt+0x7d0>
   112cc:	f5043783          	ld	a5,-176(s0)
   112d0:	0007c783          	lbu	a5,0(a5)
   112d4:	0007871b          	sext.w	a4,a5
   112d8:	f5843783          	ld	a5,-168(s0)
   112dc:	00070513          	mv	a0,a4
   112e0:	000780e7          	jalr	a5
   112e4:	fec42783          	lw	a5,-20(s0)
   112e8:	0017879b          	addiw	a5,a5,1
   112ec:	fef42623          	sw	a5,-20(s0)
   112f0:	f5043783          	ld	a5,-176(s0)
   112f4:	00178793          	addi	a5,a5,1
   112f8:	f4f43823          	sd	a5,-176(s0)
   112fc:	f5043783          	ld	a5,-176(s0)
   11300:	0007c783          	lbu	a5,0(a5)
   11304:	840794e3          	bnez	a5,10b4c <vprintfmt+0x2c>
   11308:	fec42783          	lw	a5,-20(s0)
   1130c:	00078513          	mv	a0,a5
   11310:	0b813083          	ld	ra,184(sp)
   11314:	0b013403          	ld	s0,176(sp)
   11318:	0c010113          	addi	sp,sp,192
   1131c:	00008067          	ret

0000000000011320 <printf>:
   11320:	f8010113          	addi	sp,sp,-128
   11324:	02113c23          	sd	ra,56(sp)
   11328:	02813823          	sd	s0,48(sp)
   1132c:	04010413          	addi	s0,sp,64
   11330:	fca43423          	sd	a0,-56(s0)
   11334:	00b43423          	sd	a1,8(s0)
   11338:	00c43823          	sd	a2,16(s0)
   1133c:	00d43c23          	sd	a3,24(s0)
   11340:	02e43023          	sd	a4,32(s0)
   11344:	02f43423          	sd	a5,40(s0)
   11348:	03043823          	sd	a6,48(s0)
   1134c:	03143c23          	sd	a7,56(s0)
   11350:	fe042623          	sw	zero,-20(s0)
   11354:	04040793          	addi	a5,s0,64
   11358:	fcf43023          	sd	a5,-64(s0)
   1135c:	fc043783          	ld	a5,-64(s0)
   11360:	fc878793          	addi	a5,a5,-56
   11364:	fcf43823          	sd	a5,-48(s0)
   11368:	fd043783          	ld	a5,-48(s0)
   1136c:	00078613          	mv	a2,a5
   11370:	fc843583          	ld	a1,-56(s0)
   11374:	fffff517          	auipc	a0,0xfffff
   11378:	0e050513          	addi	a0,a0,224 # 10454 <putc>
   1137c:	fffff097          	auipc	ra,0xfffff
   11380:	7a4080e7          	jalr	1956(ra) # 10b20 <vprintfmt>
   11384:	00050793          	mv	a5,a0
   11388:	fef42623          	sw	a5,-20(s0)
   1138c:	00100793          	li	a5,1
   11390:	fef43023          	sd	a5,-32(s0)
   11394:	00003797          	auipc	a5,0x3
   11398:	c7478793          	addi	a5,a5,-908 # 14008 <tail>
   1139c:	0007a783          	lw	a5,0(a5)
   113a0:	0017871b          	addiw	a4,a5,1
   113a4:	0007069b          	sext.w	a3,a4
   113a8:	00003717          	auipc	a4,0x3
   113ac:	c6070713          	addi	a4,a4,-928 # 14008 <tail>
   113b0:	00d72023          	sw	a3,0(a4)
   113b4:	00003717          	auipc	a4,0x3
   113b8:	c5c70713          	addi	a4,a4,-932 # 14010 <buffer>
   113bc:	00f707b3          	add	a5,a4,a5
   113c0:	00078023          	sb	zero,0(a5)
   113c4:	00003797          	auipc	a5,0x3
   113c8:	c4478793          	addi	a5,a5,-956 # 14008 <tail>
   113cc:	0007a603          	lw	a2,0(a5)
   113d0:	fe043703          	ld	a4,-32(s0)
   113d4:	00003697          	auipc	a3,0x3
   113d8:	c3c68693          	addi	a3,a3,-964 # 14010 <buffer>
   113dc:	fd843783          	ld	a5,-40(s0)
   113e0:	04000893          	li	a7,64
   113e4:	00070513          	mv	a0,a4
   113e8:	00068593          	mv	a1,a3
   113ec:	00060613          	mv	a2,a2
   113f0:	00000073          	ecall
   113f4:	00050793          	mv	a5,a0
   113f8:	fcf43c23          	sd	a5,-40(s0)
   113fc:	00003797          	auipc	a5,0x3
   11400:	c0c78793          	addi	a5,a5,-1012 # 14008 <tail>
   11404:	0007a023          	sw	zero,0(a5)
   11408:	fec42783          	lw	a5,-20(s0)
   1140c:	00078513          	mv	a0,a5
   11410:	03813083          	ld	ra,56(sp)
   11414:	03013403          	ld	s0,48(sp)
   11418:	08010113          	addi	sp,sp,128
   1141c:	00008067          	ret
