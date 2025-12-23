
uapp:     file format elf64-littleriscv


Disassembly of section .text:

00000000000100e8 <_start>:
   100e8:	1b50006f          	j	10a9c <main>

00000000000100ec <atoi>:
   100ec:	fd010113          	addi	sp,sp,-48
   100f0:	02113423          	sd	ra,40(sp)
   100f4:	02813023          	sd	s0,32(sp)
   100f8:	03010413          	addi	s0,sp,48
   100fc:	fca43c23          	sd	a0,-40(s0)
   10100:	fe042623          	sw	zero,-20(s0)
   10104:	fd843503          	ld	a0,-40(s0)
   10108:	281010ef          	jal	11b88 <strlen>
   1010c:	00050793          	mv	a5,a0
   10110:	fef42223          	sw	a5,-28(s0)
   10114:	fe042423          	sw	zero,-24(s0)
   10118:	0500006f          	j	10168 <atoi+0x7c>
   1011c:	fec42783          	lw	a5,-20(s0)
   10120:	00078713          	mv	a4,a5
   10124:	00070793          	mv	a5,a4
   10128:	0027979b          	slliw	a5,a5,0x2
   1012c:	00e787bb          	addw	a5,a5,a4
   10130:	0017979b          	slliw	a5,a5,0x1
   10134:	0007871b          	sext.w	a4,a5
   10138:	fe842783          	lw	a5,-24(s0)
   1013c:	fd843683          	ld	a3,-40(s0)
   10140:	00f687b3          	add	a5,a3,a5
   10144:	0007c783          	lbu	a5,0(a5)
   10148:	0007879b          	sext.w	a5,a5
   1014c:	00f707bb          	addw	a5,a4,a5
   10150:	0007879b          	sext.w	a5,a5
   10154:	fd07879b          	addiw	a5,a5,-48
   10158:	fef42623          	sw	a5,-20(s0)
   1015c:	fe842783          	lw	a5,-24(s0)
   10160:	0017879b          	addiw	a5,a5,1
   10164:	fef42423          	sw	a5,-24(s0)
   10168:	fe842783          	lw	a5,-24(s0)
   1016c:	00078713          	mv	a4,a5
   10170:	fe442783          	lw	a5,-28(s0)
   10174:	0007071b          	sext.w	a4,a4
   10178:	0007879b          	sext.w	a5,a5
   1017c:	faf740e3          	blt	a4,a5,1011c <atoi+0x30>
   10180:	fec42783          	lw	a5,-20(s0)
   10184:	00078513          	mv	a0,a5
   10188:	02813083          	ld	ra,40(sp)
   1018c:	02013403          	ld	s0,32(sp)
   10190:	03010113          	addi	sp,sp,48
   10194:	00008067          	ret

0000000000010198 <get_param>:
   10198:	fd010113          	addi	sp,sp,-48
   1019c:	02813423          	sd	s0,40(sp)
   101a0:	03010413          	addi	s0,sp,48
   101a4:	fca43c23          	sd	a0,-40(s0)
   101a8:	0100006f          	j	101b8 <get_param+0x20>
   101ac:	fd843783          	ld	a5,-40(s0)
   101b0:	00178793          	addi	a5,a5,1
   101b4:	fcf43c23          	sd	a5,-40(s0)
   101b8:	fd843783          	ld	a5,-40(s0)
   101bc:	0007c783          	lbu	a5,0(a5)
   101c0:	00078713          	mv	a4,a5
   101c4:	02000793          	li	a5,32
   101c8:	fef702e3          	beq	a4,a5,101ac <get_param+0x14>
   101cc:	fe042623          	sw	zero,-20(s0)
   101d0:	0300006f          	j	10200 <get_param+0x68>
   101d4:	fd843703          	ld	a4,-40(s0)
   101d8:	00170793          	addi	a5,a4,1
   101dc:	fcf43c23          	sd	a5,-40(s0)
   101e0:	fec42783          	lw	a5,-20(s0)
   101e4:	0017869b          	addiw	a3,a5,1
   101e8:	fed42623          	sw	a3,-20(s0)
   101ec:	00074703          	lbu	a4,0(a4)
   101f0:	00003697          	auipc	a3,0x3
   101f4:	e1068693          	addi	a3,a3,-496 # 13000 <string_buf>
   101f8:	00f687b3          	add	a5,a3,a5
   101fc:	00e78023          	sb	a4,0(a5)
   10200:	fd843783          	ld	a5,-40(s0)
   10204:	0007c783          	lbu	a5,0(a5)
   10208:	00078c63          	beqz	a5,10220 <get_param+0x88>
   1020c:	fd843783          	ld	a5,-40(s0)
   10210:	0007c783          	lbu	a5,0(a5)
   10214:	00078713          	mv	a4,a5
   10218:	02000793          	li	a5,32
   1021c:	faf71ce3          	bne	a4,a5,101d4 <get_param+0x3c>
   10220:	00003717          	auipc	a4,0x3
   10224:	de070713          	addi	a4,a4,-544 # 13000 <string_buf>
   10228:	fec42783          	lw	a5,-20(s0)
   1022c:	00f707b3          	add	a5,a4,a5
   10230:	00078023          	sb	zero,0(a5)
   10234:	00003797          	auipc	a5,0x3
   10238:	dcc78793          	addi	a5,a5,-564 # 13000 <string_buf>
   1023c:	00078513          	mv	a0,a5
   10240:	02813403          	ld	s0,40(sp)
   10244:	03010113          	addi	sp,sp,48
   10248:	00008067          	ret

000000000001024c <get_string>:
   1024c:	fd010113          	addi	sp,sp,-48
   10250:	02113423          	sd	ra,40(sp)
   10254:	02813023          	sd	s0,32(sp)
   10258:	03010413          	addi	s0,sp,48
   1025c:	fca43c23          	sd	a0,-40(s0)
   10260:	0100006f          	j	10270 <get_string+0x24>
   10264:	fd843783          	ld	a5,-40(s0)
   10268:	00178793          	addi	a5,a5,1
   1026c:	fcf43c23          	sd	a5,-40(s0)
   10270:	fd843783          	ld	a5,-40(s0)
   10274:	0007c783          	lbu	a5,0(a5)
   10278:	00078713          	mv	a4,a5
   1027c:	02000793          	li	a5,32
   10280:	fef702e3          	beq	a4,a5,10264 <get_string+0x18>
   10284:	fd843783          	ld	a5,-40(s0)
   10288:	0007c783          	lbu	a5,0(a5)
   1028c:	00078713          	mv	a4,a5
   10290:	02200793          	li	a5,34
   10294:	06f71c63          	bne	a4,a5,1030c <get_string+0xc0>
   10298:	fd843783          	ld	a5,-40(s0)
   1029c:	00178793          	addi	a5,a5,1
   102a0:	fcf43c23          	sd	a5,-40(s0)
   102a4:	fe042623          	sw	zero,-20(s0)
   102a8:	0300006f          	j	102d8 <get_string+0x8c>
   102ac:	fd843703          	ld	a4,-40(s0)
   102b0:	00170793          	addi	a5,a4,1
   102b4:	fcf43c23          	sd	a5,-40(s0)
   102b8:	fec42783          	lw	a5,-20(s0)
   102bc:	0017869b          	addiw	a3,a5,1
   102c0:	fed42623          	sw	a3,-20(s0)
   102c4:	00074703          	lbu	a4,0(a4)
   102c8:	00003697          	auipc	a3,0x3
   102cc:	d3868693          	addi	a3,a3,-712 # 13000 <string_buf>
   102d0:	00f687b3          	add	a5,a3,a5
   102d4:	00e78023          	sb	a4,0(a5)
   102d8:	fd843783          	ld	a5,-40(s0)
   102dc:	0007c783          	lbu	a5,0(a5)
   102e0:	00078713          	mv	a4,a5
   102e4:	02200793          	li	a5,34
   102e8:	fcf712e3          	bne	a4,a5,102ac <get_string+0x60>
   102ec:	00003717          	auipc	a4,0x3
   102f0:	d1470713          	addi	a4,a4,-748 # 13000 <string_buf>
   102f4:	fec42783          	lw	a5,-20(s0)
   102f8:	00f707b3          	add	a5,a4,a5
   102fc:	00078023          	sb	zero,0(a5)
   10300:	00003797          	auipc	a5,0x3
   10304:	d0078793          	addi	a5,a5,-768 # 13000 <string_buf>
   10308:	0100006f          	j	10318 <get_string+0xcc>
   1030c:	fd843503          	ld	a0,-40(s0)
   10310:	e89ff0ef          	jal	10198 <get_param>
   10314:	00050793          	mv	a5,a0
   10318:	00078513          	mv	a0,a5
   1031c:	02813083          	ld	ra,40(sp)
   10320:	02013403          	ld	s0,32(sp)
   10324:	03010113          	addi	sp,sp,48
   10328:	00008067          	ret

000000000001032c <parse_cmd>:
   1032c:	c9010113          	addi	sp,sp,-880
   10330:	36113423          	sd	ra,872(sp)
   10334:	36813023          	sd	s0,864(sp)
   10338:	34913c23          	sd	s1,856(sp)
   1033c:	35213823          	sd	s2,848(sp)
   10340:	35313423          	sd	s3,840(sp)
   10344:	35413023          	sd	s4,832(sp)
   10348:	33513c23          	sd	s5,824(sp)
   1034c:	33613823          	sd	s6,816(sp)
   10350:	33713423          	sd	s7,808(sp)
   10354:	33813023          	sd	s8,800(sp)
   10358:	31913c23          	sd	s9,792(sp)
   1035c:	31a13823          	sd	s10,784(sp)
   10360:	31b13423          	sd	s11,776(sp)
   10364:	37010413          	addi	s0,sp,880
   10368:	d0a43423          	sd	a0,-760(s0)
   1036c:	00058793          	mv	a5,a1
   10370:	d0f42223          	sw	a5,-764(s0)
   10374:	d0843783          	ld	a5,-760(s0)
   10378:	0007c783          	lbu	a5,0(a5)
   1037c:	00078713          	mv	a4,a5
   10380:	06500793          	li	a5,101
   10384:	0af71863          	bne	a4,a5,10434 <parse_cmd+0x108>
   10388:	d0843783          	ld	a5,-760(s0)
   1038c:	00178793          	addi	a5,a5,1
   10390:	0007c783          	lbu	a5,0(a5)
   10394:	00078713          	mv	a4,a5
   10398:	06300793          	li	a5,99
   1039c:	08f71c63          	bne	a4,a5,10434 <parse_cmd+0x108>
   103a0:	d0843783          	ld	a5,-760(s0)
   103a4:	00278793          	addi	a5,a5,2
   103a8:	0007c783          	lbu	a5,0(a5)
   103ac:	00078713          	mv	a4,a5
   103b0:	06800793          	li	a5,104
   103b4:	08f71063          	bne	a4,a5,10434 <parse_cmd+0x108>
   103b8:	d0843783          	ld	a5,-760(s0)
   103bc:	00378793          	addi	a5,a5,3
   103c0:	0007c783          	lbu	a5,0(a5)
   103c4:	00078713          	mv	a4,a5
   103c8:	06f00793          	li	a5,111
   103cc:	06f71463          	bne	a4,a5,10434 <parse_cmd+0x108>
   103d0:	d0843783          	ld	a5,-760(s0)
   103d4:	00478793          	addi	a5,a5,4
   103d8:	d0f43423          	sd	a5,-760(s0)
   103dc:	d0843503          	ld	a0,-760(s0)
   103e0:	e6dff0ef          	jal	1024c <get_string>
   103e4:	f6a43823          	sd	a0,-144(s0)
   103e8:	f7043503          	ld	a0,-144(s0)
   103ec:	79c010ef          	jal	11b88 <strlen>
   103f0:	00050793          	mv	a5,a0
   103f4:	d0f42223          	sw	a5,-764(s0)
   103f8:	d0442783          	lw	a5,-764(s0)
   103fc:	d0843703          	ld	a4,-760(s0)
   10400:	00f707b3          	add	a5,a4,a5
   10404:	d0f43423          	sd	a5,-760(s0)
   10408:	d0442783          	lw	a5,-764(s0)
   1040c:	00078613          	mv	a2,a5
   10410:	f7043583          	ld	a1,-144(s0)
   10414:	00100513          	li	a0,1
   10418:	7bc010ef          	jal	11bd4 <write>
   1041c:	00100613          	li	a2,1
   10420:	00002597          	auipc	a1,0x2
   10424:	ab058593          	addi	a1,a1,-1360 # 11ed0 <lseek+0x74>
   10428:	00100513          	li	a0,1
   1042c:	7a8010ef          	jal	11bd4 <write>
   10430:	62c0006f          	j	10a5c <parse_cmd+0x730>
   10434:	d0843783          	ld	a5,-760(s0)
   10438:	0007c783          	lbu	a5,0(a5)
   1043c:	00078713          	mv	a4,a5
   10440:	06300793          	li	a5,99
   10444:	16f71663          	bne	a4,a5,105b0 <parse_cmd+0x284>
   10448:	d0843783          	ld	a5,-760(s0)
   1044c:	00178793          	addi	a5,a5,1
   10450:	0007c783          	lbu	a5,0(a5)
   10454:	00078713          	mv	a4,a5
   10458:	06100793          	li	a5,97
   1045c:	14f71a63          	bne	a4,a5,105b0 <parse_cmd+0x284>
   10460:	d0843783          	ld	a5,-760(s0)
   10464:	00278793          	addi	a5,a5,2
   10468:	0007c783          	lbu	a5,0(a5)
   1046c:	00078713          	mv	a4,a5
   10470:	07400793          	li	a5,116
   10474:	12f71e63          	bne	a4,a5,105b0 <parse_cmd+0x284>
   10478:	d0843783          	ld	a5,-760(s0)
   1047c:	00378793          	addi	a5,a5,3
   10480:	00078513          	mv	a0,a5
   10484:	d15ff0ef          	jal	10198 <get_param>
   10488:	f6a43423          	sd	a0,-152(s0)
   1048c:	00100593          	li	a1,1
   10490:	f6843503          	ld	a0,-152(s0)
   10494:	135010ef          	jal	11dc8 <open>
   10498:	00050793          	mv	a5,a0
   1049c:	f6f42223          	sw	a5,-156(s0)
   104a0:	f6442783          	lw	a5,-156(s0)
   104a4:	0007871b          	sext.w	a4,a5
   104a8:	fff00793          	li	a5,-1
   104ac:	00f71c63          	bne	a4,a5,104c4 <parse_cmd+0x198>
   104b0:	f6843583          	ld	a1,-152(s0)
   104b4:	00002517          	auipc	a0,0x2
   104b8:	a2450513          	addi	a0,a0,-1500 # 11ed8 <lseek+0x7c>
   104bc:	5cc010ef          	jal	11a88 <printf>
   104c0:	59c0006f          	j	10a5c <parse_cmd+0x730>
   104c4:	d1840713          	addi	a4,s0,-744
   104c8:	f6442783          	lw	a5,-156(s0)
   104cc:	1fd00613          	li	a2,509
   104d0:	00070593          	mv	a1,a4
   104d4:	00078513          	mv	a0,a5
   104d8:	021010ef          	jal	11cf8 <read>
   104dc:	00050793          	mv	a5,a0
   104e0:	f6f42023          	sw	a5,-160(s0)
   104e4:	f6042783          	lw	a5,-160(s0)
   104e8:	0007879b          	sext.w	a5,a5
   104ec:	02079263          	bnez	a5,10510 <parse_cmd+0x1e4>
   104f0:	f8f44783          	lbu	a5,-113(s0)
   104f4:	0ff7f713          	zext.b	a4,a5
   104f8:	00a00793          	li	a5,10
   104fc:	0af70063          	beq	a4,a5,1059c <parse_cmd+0x270>
   10500:	00002517          	auipc	a0,0x2
   10504:	9f050513          	addi	a0,a0,-1552 # 11ef0 <lseek+0x94>
   10508:	580010ef          	jal	11a88 <printf>
   1050c:	0900006f          	j	1059c <parse_cmd+0x270>
   10510:	f8042423          	sw	zero,-120(s0)
   10514:	06c0006f          	j	10580 <parse_cmd+0x254>
   10518:	f8842783          	lw	a5,-120(s0)
   1051c:	f9078793          	addi	a5,a5,-112
   10520:	008787b3          	add	a5,a5,s0
   10524:	d887c783          	lbu	a5,-632(a5)
   10528:	00079e63          	bnez	a5,10544 <parse_cmd+0x218>
   1052c:	00100613          	li	a2,1
   10530:	00002597          	auipc	a1,0x2
   10534:	9c858593          	addi	a1,a1,-1592 # 11ef8 <lseek+0x9c>
   10538:	00100513          	li	a0,1
   1053c:	698010ef          	jal	11bd4 <write>
   10540:	0200006f          	j	10560 <parse_cmd+0x234>
   10544:	d1840713          	addi	a4,s0,-744
   10548:	f8842783          	lw	a5,-120(s0)
   1054c:	00f707b3          	add	a5,a4,a5
   10550:	00100613          	li	a2,1
   10554:	00078593          	mv	a1,a5
   10558:	00100513          	li	a0,1
   1055c:	678010ef          	jal	11bd4 <write>
   10560:	f8842783          	lw	a5,-120(s0)
   10564:	f9078793          	addi	a5,a5,-112
   10568:	008787b3          	add	a5,a5,s0
   1056c:	d887c783          	lbu	a5,-632(a5)
   10570:	f8f407a3          	sb	a5,-113(s0)
   10574:	f8842783          	lw	a5,-120(s0)
   10578:	0017879b          	addiw	a5,a5,1
   1057c:	f8f42423          	sw	a5,-120(s0)
   10580:	f8842783          	lw	a5,-120(s0)
   10584:	00078713          	mv	a4,a5
   10588:	f6042783          	lw	a5,-160(s0)
   1058c:	0007071b          	sext.w	a4,a4
   10590:	0007879b          	sext.w	a5,a5
   10594:	f8f742e3          	blt	a4,a5,10518 <parse_cmd+0x1ec>
   10598:	f2dff06f          	j	104c4 <parse_cmd+0x198>
   1059c:	00000013          	nop
   105a0:	f6442783          	lw	a5,-156(s0)
   105a4:	00078513          	mv	a0,a5
   105a8:	069010ef          	jal	11e10 <close>
   105ac:	4b00006f          	j	10a5c <parse_cmd+0x730>
   105b0:	d0843783          	ld	a5,-760(s0)
   105b4:	0007c783          	lbu	a5,0(a5)
   105b8:	00078713          	mv	a4,a5
   105bc:	06500793          	li	a5,101
   105c0:	48f71663          	bne	a4,a5,10a4c <parse_cmd+0x720>
   105c4:	d0843783          	ld	a5,-760(s0)
   105c8:	00178793          	addi	a5,a5,1
   105cc:	0007c783          	lbu	a5,0(a5)
   105d0:	00078713          	mv	a4,a5
   105d4:	06400793          	li	a5,100
   105d8:	46f71a63          	bne	a4,a5,10a4c <parse_cmd+0x720>
   105dc:	d0843783          	ld	a5,-760(s0)
   105e0:	00278793          	addi	a5,a5,2
   105e4:	0007c783          	lbu	a5,0(a5)
   105e8:	00078713          	mv	a4,a5
   105ec:	06900793          	li	a5,105
   105f0:	44f71e63          	bne	a4,a5,10a4c <parse_cmd+0x720>
   105f4:	d0843783          	ld	a5,-760(s0)
   105f8:	00378793          	addi	a5,a5,3
   105fc:	0007c783          	lbu	a5,0(a5)
   10600:	00078713          	mv	a4,a5
   10604:	07400793          	li	a5,116
   10608:	44f71263          	bne	a4,a5,10a4c <parse_cmd+0x720>
   1060c:	00010793          	mv	a5,sp
   10610:	00078493          	mv	s1,a5
   10614:	d0843783          	ld	a5,-760(s0)
   10618:	00478793          	addi	a5,a5,4
   1061c:	d0f43423          	sd	a5,-760(s0)
   10620:	0100006f          	j	10630 <parse_cmd+0x304>
   10624:	d0843783          	ld	a5,-760(s0)
   10628:	00178793          	addi	a5,a5,1
   1062c:	d0f43423          	sd	a5,-760(s0)
   10630:	d0843783          	ld	a5,-760(s0)
   10634:	0007c783          	lbu	a5,0(a5)
   10638:	00078713          	mv	a4,a5
   1063c:	02000793          	li	a5,32
   10640:	00f71863          	bne	a4,a5,10650 <parse_cmd+0x324>
   10644:	d0843783          	ld	a5,-760(s0)
   10648:	0007c783          	lbu	a5,0(a5)
   1064c:	fc079ce3          	bnez	a5,10624 <parse_cmd+0x2f8>
   10650:	d0843503          	ld	a0,-760(s0)
   10654:	b45ff0ef          	jal	10198 <get_param>
   10658:	f4a43c23          	sd	a0,-168(s0)
   1065c:	f5843503          	ld	a0,-168(s0)
   10660:	528010ef          	jal	11b88 <strlen>
   10664:	00050793          	mv	a5,a0
   10668:	f4f42a23          	sw	a5,-172(s0)
   1066c:	f5442783          	lw	a5,-172(s0)
   10670:	0017879b          	addiw	a5,a5,1
   10674:	0007879b          	sext.w	a5,a5
   10678:	00078713          	mv	a4,a5
   1067c:	fff70713          	addi	a4,a4,-1
   10680:	f4e43423          	sd	a4,-184(s0)
   10684:	00078713          	mv	a4,a5
   10688:	cee43823          	sd	a4,-784(s0)
   1068c:	ce043c23          	sd	zero,-776(s0)
   10690:	cf043703          	ld	a4,-784(s0)
   10694:	03d75713          	srli	a4,a4,0x3d
   10698:	cf843683          	ld	a3,-776(s0)
   1069c:	00369693          	slli	a3,a3,0x3
   106a0:	c8d43c23          	sd	a3,-872(s0)
   106a4:	c9843683          	ld	a3,-872(s0)
   106a8:	00d76733          	or	a4,a4,a3
   106ac:	c8e43c23          	sd	a4,-872(s0)
   106b0:	cf043703          	ld	a4,-784(s0)
   106b4:	00371713          	slli	a4,a4,0x3
   106b8:	c8e43823          	sd	a4,-880(s0)
   106bc:	00078713          	mv	a4,a5
   106c0:	cee43023          	sd	a4,-800(s0)
   106c4:	ce043423          	sd	zero,-792(s0)
   106c8:	ce043703          	ld	a4,-800(s0)
   106cc:	03d75713          	srli	a4,a4,0x3d
   106d0:	ce843683          	ld	a3,-792(s0)
   106d4:	00369d93          	slli	s11,a3,0x3
   106d8:	01b76db3          	or	s11,a4,s11
   106dc:	ce043703          	ld	a4,-800(s0)
   106e0:	00371d13          	slli	s10,a4,0x3
   106e4:	00f78793          	addi	a5,a5,15
   106e8:	0047d793          	srli	a5,a5,0x4
   106ec:	00479793          	slli	a5,a5,0x4
   106f0:	40f10133          	sub	sp,sp,a5
   106f4:	00010793          	mv	a5,sp
   106f8:	00078793          	mv	a5,a5
   106fc:	f4f43023          	sd	a5,-192(s0)
   10700:	f8042223          	sw	zero,-124(s0)
   10704:	0300006f          	j	10734 <parse_cmd+0x408>
   10708:	f8442783          	lw	a5,-124(s0)
   1070c:	f5843703          	ld	a4,-168(s0)
   10710:	00f707b3          	add	a5,a4,a5
   10714:	0007c703          	lbu	a4,0(a5)
   10718:	f4043683          	ld	a3,-192(s0)
   1071c:	f8442783          	lw	a5,-124(s0)
   10720:	00f687b3          	add	a5,a3,a5
   10724:	00e78023          	sb	a4,0(a5)
   10728:	f8442783          	lw	a5,-124(s0)
   1072c:	0017879b          	addiw	a5,a5,1
   10730:	f8f42223          	sw	a5,-124(s0)
   10734:	f8442783          	lw	a5,-124(s0)
   10738:	00078713          	mv	a4,a5
   1073c:	f5442783          	lw	a5,-172(s0)
   10740:	0007071b          	sext.w	a4,a4
   10744:	0007879b          	sext.w	a5,a5
   10748:	fcf740e3          	blt	a4,a5,10708 <parse_cmd+0x3dc>
   1074c:	f4043703          	ld	a4,-192(s0)
   10750:	f5442783          	lw	a5,-172(s0)
   10754:	00f707b3          	add	a5,a4,a5
   10758:	00078023          	sb	zero,0(a5)
   1075c:	f5442783          	lw	a5,-172(s0)
   10760:	d0843703          	ld	a4,-760(s0)
   10764:	00f707b3          	add	a5,a4,a5
   10768:	d0f43423          	sd	a5,-760(s0)
   1076c:	0100006f          	j	1077c <parse_cmd+0x450>
   10770:	d0843783          	ld	a5,-760(s0)
   10774:	00178793          	addi	a5,a5,1
   10778:	d0f43423          	sd	a5,-760(s0)
   1077c:	d0843783          	ld	a5,-760(s0)
   10780:	0007c783          	lbu	a5,0(a5)
   10784:	00078713          	mv	a4,a5
   10788:	02000793          	li	a5,32
   1078c:	00f71863          	bne	a4,a5,1079c <parse_cmd+0x470>
   10790:	d0843783          	ld	a5,-760(s0)
   10794:	0007c783          	lbu	a5,0(a5)
   10798:	fc079ce3          	bnez	a5,10770 <parse_cmd+0x444>
   1079c:	d0843503          	ld	a0,-760(s0)
   107a0:	9f9ff0ef          	jal	10198 <get_param>
   107a4:	f4a43c23          	sd	a0,-168(s0)
   107a8:	f5843503          	ld	a0,-168(s0)
   107ac:	3dc010ef          	jal	11b88 <strlen>
   107b0:	00050793          	mv	a5,a0
   107b4:	f4f42a23          	sw	a5,-172(s0)
   107b8:	f5442783          	lw	a5,-172(s0)
   107bc:	0017879b          	addiw	a5,a5,1
   107c0:	0007879b          	sext.w	a5,a5
   107c4:	00078713          	mv	a4,a5
   107c8:	fff70713          	addi	a4,a4,-1
   107cc:	f2e43c23          	sd	a4,-200(s0)
   107d0:	00078713          	mv	a4,a5
   107d4:	cce43823          	sd	a4,-816(s0)
   107d8:	cc043c23          	sd	zero,-808(s0)
   107dc:	cd043703          	ld	a4,-816(s0)
   107e0:	03d75713          	srli	a4,a4,0x3d
   107e4:	cd843683          	ld	a3,-808(s0)
   107e8:	00369c93          	slli	s9,a3,0x3
   107ec:	01976cb3          	or	s9,a4,s9
   107f0:	cd043703          	ld	a4,-816(s0)
   107f4:	00371c13          	slli	s8,a4,0x3
   107f8:	00078713          	mv	a4,a5
   107fc:	cce43023          	sd	a4,-832(s0)
   10800:	cc043423          	sd	zero,-824(s0)
   10804:	cc043703          	ld	a4,-832(s0)
   10808:	03d75713          	srli	a4,a4,0x3d
   1080c:	cc843683          	ld	a3,-824(s0)
   10810:	00369b93          	slli	s7,a3,0x3
   10814:	01776bb3          	or	s7,a4,s7
   10818:	cc043703          	ld	a4,-832(s0)
   1081c:	00371b13          	slli	s6,a4,0x3
   10820:	00f78793          	addi	a5,a5,15
   10824:	0047d793          	srli	a5,a5,0x4
   10828:	00479793          	slli	a5,a5,0x4
   1082c:	40f10133          	sub	sp,sp,a5
   10830:	00010793          	mv	a5,sp
   10834:	00078793          	mv	a5,a5
   10838:	f2f43823          	sd	a5,-208(s0)
   1083c:	f8042023          	sw	zero,-128(s0)
   10840:	0300006f          	j	10870 <parse_cmd+0x544>
   10844:	f8042783          	lw	a5,-128(s0)
   10848:	f5843703          	ld	a4,-168(s0)
   1084c:	00f707b3          	add	a5,a4,a5
   10850:	0007c703          	lbu	a4,0(a5)
   10854:	f3043683          	ld	a3,-208(s0)
   10858:	f8042783          	lw	a5,-128(s0)
   1085c:	00f687b3          	add	a5,a3,a5
   10860:	00e78023          	sb	a4,0(a5)
   10864:	f8042783          	lw	a5,-128(s0)
   10868:	0017879b          	addiw	a5,a5,1
   1086c:	f8f42023          	sw	a5,-128(s0)
   10870:	f8042783          	lw	a5,-128(s0)
   10874:	00078713          	mv	a4,a5
   10878:	f5442783          	lw	a5,-172(s0)
   1087c:	0007071b          	sext.w	a4,a4
   10880:	0007879b          	sext.w	a5,a5
   10884:	fcf740e3          	blt	a4,a5,10844 <parse_cmd+0x518>
   10888:	f3043703          	ld	a4,-208(s0)
   1088c:	f5442783          	lw	a5,-172(s0)
   10890:	00f707b3          	add	a5,a4,a5
   10894:	00078023          	sb	zero,0(a5)
   10898:	f5442783          	lw	a5,-172(s0)
   1089c:	d0843703          	ld	a4,-760(s0)
   108a0:	00f707b3          	add	a5,a4,a5
   108a4:	d0f43423          	sd	a5,-760(s0)
   108a8:	0100006f          	j	108b8 <parse_cmd+0x58c>
   108ac:	d0843783          	ld	a5,-760(s0)
   108b0:	00178793          	addi	a5,a5,1
   108b4:	d0f43423          	sd	a5,-760(s0)
   108b8:	d0843783          	ld	a5,-760(s0)
   108bc:	0007c783          	lbu	a5,0(a5)
   108c0:	00078713          	mv	a4,a5
   108c4:	02000793          	li	a5,32
   108c8:	00f71863          	bne	a4,a5,108d8 <parse_cmd+0x5ac>
   108cc:	d0843783          	ld	a5,-760(s0)
   108d0:	0007c783          	lbu	a5,0(a5)
   108d4:	fc079ce3          	bnez	a5,108ac <parse_cmd+0x580>
   108d8:	d0843503          	ld	a0,-760(s0)
   108dc:	971ff0ef          	jal	1024c <get_string>
   108e0:	f4a43c23          	sd	a0,-168(s0)
   108e4:	f5843503          	ld	a0,-168(s0)
   108e8:	2a0010ef          	jal	11b88 <strlen>
   108ec:	00050793          	mv	a5,a0
   108f0:	f4f42a23          	sw	a5,-172(s0)
   108f4:	f5442783          	lw	a5,-172(s0)
   108f8:	0017879b          	addiw	a5,a5,1
   108fc:	0007879b          	sext.w	a5,a5
   10900:	00078713          	mv	a4,a5
   10904:	fff70713          	addi	a4,a4,-1
   10908:	f2e43423          	sd	a4,-216(s0)
   1090c:	00078713          	mv	a4,a5
   10910:	cae43823          	sd	a4,-848(s0)
   10914:	ca043c23          	sd	zero,-840(s0)
   10918:	cb043703          	ld	a4,-848(s0)
   1091c:	03d75713          	srli	a4,a4,0x3d
   10920:	cb843683          	ld	a3,-840(s0)
   10924:	00369a93          	slli	s5,a3,0x3
   10928:	01576ab3          	or	s5,a4,s5
   1092c:	cb043703          	ld	a4,-848(s0)
   10930:	00371a13          	slli	s4,a4,0x3
   10934:	00078713          	mv	a4,a5
   10938:	cae43023          	sd	a4,-864(s0)
   1093c:	ca043423          	sd	zero,-856(s0)
   10940:	ca043703          	ld	a4,-864(s0)
   10944:	03d75713          	srli	a4,a4,0x3d
   10948:	ca843683          	ld	a3,-856(s0)
   1094c:	00369993          	slli	s3,a3,0x3
   10950:	013769b3          	or	s3,a4,s3
   10954:	ca043703          	ld	a4,-864(s0)
   10958:	00371913          	slli	s2,a4,0x3
   1095c:	00f78793          	addi	a5,a5,15
   10960:	0047d793          	srli	a5,a5,0x4
   10964:	00479793          	slli	a5,a5,0x4
   10968:	40f10133          	sub	sp,sp,a5
   1096c:	00010793          	mv	a5,sp
   10970:	00078793          	mv	a5,a5
   10974:	f2f43023          	sd	a5,-224(s0)
   10978:	f6042e23          	sw	zero,-132(s0)
   1097c:	0300006f          	j	109ac <parse_cmd+0x680>
   10980:	f7c42783          	lw	a5,-132(s0)
   10984:	f5843703          	ld	a4,-168(s0)
   10988:	00f707b3          	add	a5,a4,a5
   1098c:	0007c703          	lbu	a4,0(a5)
   10990:	f2043683          	ld	a3,-224(s0)
   10994:	f7c42783          	lw	a5,-132(s0)
   10998:	00f687b3          	add	a5,a3,a5
   1099c:	00e78023          	sb	a4,0(a5)
   109a0:	f7c42783          	lw	a5,-132(s0)
   109a4:	0017879b          	addiw	a5,a5,1
   109a8:	f6f42e23          	sw	a5,-132(s0)
   109ac:	f7c42783          	lw	a5,-132(s0)
   109b0:	00078713          	mv	a4,a5
   109b4:	f5442783          	lw	a5,-172(s0)
   109b8:	0007071b          	sext.w	a4,a4
   109bc:	0007879b          	sext.w	a5,a5
   109c0:	fcf740e3          	blt	a4,a5,10980 <parse_cmd+0x654>
   109c4:	f2043703          	ld	a4,-224(s0)
   109c8:	f5442783          	lw	a5,-172(s0)
   109cc:	00f707b3          	add	a5,a4,a5
   109d0:	00078023          	sb	zero,0(a5)
   109d4:	f5442783          	lw	a5,-172(s0)
   109d8:	d0843703          	ld	a4,-760(s0)
   109dc:	00f707b3          	add	a5,a4,a5
   109e0:	d0f43423          	sd	a5,-760(s0)
   109e4:	f3043503          	ld	a0,-208(s0)
   109e8:	f04ff0ef          	jal	100ec <atoi>
   109ec:	00050793          	mv	a5,a0
   109f0:	f0f42e23          	sw	a5,-228(s0)
   109f4:	00300593          	li	a1,3
   109f8:	f4043503          	ld	a0,-192(s0)
   109fc:	3cc010ef          	jal	11dc8 <open>
   10a00:	00050793          	mv	a5,a0
   10a04:	f0f42c23          	sw	a5,-232(s0)
   10a08:	f1c42703          	lw	a4,-228(s0)
   10a0c:	f1842783          	lw	a5,-232(s0)
   10a10:	00000613          	li	a2,0
   10a14:	00070593          	mv	a1,a4
   10a18:	00078513          	mv	a0,a5
   10a1c:	440010ef          	jal	11e5c <lseek>
   10a20:	f5442703          	lw	a4,-172(s0)
   10a24:	f1842783          	lw	a5,-232(s0)
   10a28:	00070613          	mv	a2,a4
   10a2c:	f2043583          	ld	a1,-224(s0)
   10a30:	00078513          	mv	a0,a5
   10a34:	1a0010ef          	jal	11bd4 <write>
   10a38:	f1842783          	lw	a5,-232(s0)
   10a3c:	00078513          	mv	a0,a5
   10a40:	3d0010ef          	jal	11e10 <close>
   10a44:	00048113          	mv	sp,s1
   10a48:	0140006f          	j	10a5c <parse_cmd+0x730>
   10a4c:	d0843583          	ld	a1,-760(s0)
   10a50:	00001517          	auipc	a0,0x1
   10a54:	4b050513          	addi	a0,a0,1200 # 11f00 <lseek+0xa4>
   10a58:	030010ef          	jal	11a88 <printf>
   10a5c:	c9040113          	addi	sp,s0,-880
   10a60:	36813083          	ld	ra,872(sp)
   10a64:	36013403          	ld	s0,864(sp)
   10a68:	35813483          	ld	s1,856(sp)
   10a6c:	35013903          	ld	s2,848(sp)
   10a70:	34813983          	ld	s3,840(sp)
   10a74:	34013a03          	ld	s4,832(sp)
   10a78:	33813a83          	ld	s5,824(sp)
   10a7c:	33013b03          	ld	s6,816(sp)
   10a80:	32813b83          	ld	s7,808(sp)
   10a84:	32013c03          	ld	s8,800(sp)
   10a88:	31813c83          	ld	s9,792(sp)
   10a8c:	31013d03          	ld	s10,784(sp)
   10a90:	30813d83          	ld	s11,776(sp)
   10a94:	37010113          	addi	sp,sp,880
   10a98:	00008067          	ret

0000000000010a9c <main>:
   10a9c:	f6010113          	addi	sp,sp,-160
   10aa0:	08113c23          	sd	ra,152(sp)
   10aa4:	08813823          	sd	s0,144(sp)
   10aa8:	0a010413          	addi	s0,sp,160
   10aac:	00f00613          	li	a2,15
   10ab0:	00001597          	auipc	a1,0x1
   10ab4:	46858593          	addi	a1,a1,1128 # 11f18 <lseek+0xbc>
   10ab8:	00100513          	li	a0,1
   10abc:	118010ef          	jal	11bd4 <write>
   10ac0:	00f00613          	li	a2,15
   10ac4:	00001597          	auipc	a1,0x1
   10ac8:	46458593          	addi	a1,a1,1124 # 11f28 <lseek+0xcc>
   10acc:	00200513          	li	a0,2
   10ad0:	104010ef          	jal	11bd4 <write>
   10ad4:	fe042623          	sw	zero,-20(s0)
   10ad8:	00001517          	auipc	a0,0x1
   10adc:	46050513          	addi	a0,a0,1120 # 11f38 <lseek+0xdc>
   10ae0:	7a9000ef          	jal	11a88 <printf>
   10ae4:	fe840793          	addi	a5,s0,-24
   10ae8:	00100613          	li	a2,1
   10aec:	00078593          	mv	a1,a5
   10af0:	00000513          	li	a0,0
   10af4:	204010ef          	jal	11cf8 <read>
   10af8:	fe844783          	lbu	a5,-24(s0)
   10afc:	00078713          	mv	a4,a5
   10b00:	00d00793          	li	a5,13
   10b04:	00f70a63          	beq	a4,a5,10b18 <main+0x7c>
   10b08:	fe844783          	lbu	a5,-24(s0)
   10b0c:	00078713          	mv	a4,a5
   10b10:	00a00793          	li	a5,10
   10b14:	04f71863          	bne	a4,a5,10b64 <main+0xc8>
   10b18:	00100613          	li	a2,1
   10b1c:	00001597          	auipc	a1,0x1
   10b20:	3b458593          	addi	a1,a1,948 # 11ed0 <lseek+0x74>
   10b24:	00100513          	li	a0,1
   10b28:	0ac010ef          	jal	11bd4 <write>
   10b2c:	fec42783          	lw	a5,-20(s0)
   10b30:	ff078793          	addi	a5,a5,-16
   10b34:	008787b3          	add	a5,a5,s0
   10b38:	f6078c23          	sb	zero,-136(a5)
   10b3c:	fec42703          	lw	a4,-20(s0)
   10b40:	f6840793          	addi	a5,s0,-152
   10b44:	00070593          	mv	a1,a4
   10b48:	00078513          	mv	a0,a5
   10b4c:	fe0ff0ef          	jal	1032c <parse_cmd>
   10b50:	fe042623          	sw	zero,-20(s0)
   10b54:	00001517          	auipc	a0,0x1
   10b58:	3e450513          	addi	a0,a0,996 # 11f38 <lseek+0xdc>
   10b5c:	72d000ef          	jal	11a88 <printf>
   10b60:	0740006f          	j	10bd4 <main+0x138>
   10b64:	fe844783          	lbu	a5,-24(s0)
   10b68:	00078713          	mv	a4,a5
   10b6c:	07f00793          	li	a5,127
   10b70:	02f71a63          	bne	a4,a5,10ba4 <main+0x108>
   10b74:	fec42783          	lw	a5,-20(s0)
   10b78:	0007879b          	sext.w	a5,a5
   10b7c:	f6f054e3          	blez	a5,10ae4 <main+0x48>
   10b80:	00300613          	li	a2,3
   10b84:	00001597          	auipc	a1,0x1
   10b88:	3cc58593          	addi	a1,a1,972 # 11f50 <lseek+0xf4>
   10b8c:	00100513          	li	a0,1
   10b90:	044010ef          	jal	11bd4 <write>
   10b94:	fec42783          	lw	a5,-20(s0)
   10b98:	fff7879b          	addiw	a5,a5,-1
   10b9c:	fef42623          	sw	a5,-20(s0)
   10ba0:	f45ff06f          	j	10ae4 <main+0x48>
   10ba4:	fe840793          	addi	a5,s0,-24
   10ba8:	00100613          	li	a2,1
   10bac:	00078593          	mv	a1,a5
   10bb0:	00100513          	li	a0,1
   10bb4:	020010ef          	jal	11bd4 <write>
   10bb8:	fec42783          	lw	a5,-20(s0)
   10bbc:	0017871b          	addiw	a4,a5,1
   10bc0:	fee42623          	sw	a4,-20(s0)
   10bc4:	fe844703          	lbu	a4,-24(s0)
   10bc8:	ff078793          	addi	a5,a5,-16
   10bcc:	008787b3          	add	a5,a5,s0
   10bd0:	f6e78c23          	sb	a4,-136(a5)
   10bd4:	f11ff06f          	j	10ae4 <main+0x48>

0000000000010bd8 <putc>:
   10bd8:	fe010113          	addi	sp,sp,-32
   10bdc:	00813c23          	sd	s0,24(sp)
   10be0:	02010413          	addi	s0,sp,32
   10be4:	00050793          	mv	a5,a0
   10be8:	fef42623          	sw	a5,-20(s0)
   10bec:	00003797          	auipc	a5,0x3
   10bf0:	41478793          	addi	a5,a5,1044 # 14000 <tail>
   10bf4:	0007a783          	lw	a5,0(a5)
   10bf8:	0017871b          	addiw	a4,a5,1
   10bfc:	0007069b          	sext.w	a3,a4
   10c00:	00003717          	auipc	a4,0x3
   10c04:	40070713          	addi	a4,a4,1024 # 14000 <tail>
   10c08:	00d72023          	sw	a3,0(a4)
   10c0c:	fec42703          	lw	a4,-20(s0)
   10c10:	0ff77713          	zext.b	a4,a4
   10c14:	00003697          	auipc	a3,0x3
   10c18:	3f468693          	addi	a3,a3,1012 # 14008 <buffer>
   10c1c:	00f687b3          	add	a5,a3,a5
   10c20:	00e78023          	sb	a4,0(a5)
   10c24:	fec42783          	lw	a5,-20(s0)
   10c28:	0ff7f793          	zext.b	a5,a5
   10c2c:	0007879b          	sext.w	a5,a5
   10c30:	00078513          	mv	a0,a5
   10c34:	01813403          	ld	s0,24(sp)
   10c38:	02010113          	addi	sp,sp,32
   10c3c:	00008067          	ret

0000000000010c40 <isspace>:
   10c40:	fe010113          	addi	sp,sp,-32
   10c44:	00813c23          	sd	s0,24(sp)
   10c48:	02010413          	addi	s0,sp,32
   10c4c:	00050793          	mv	a5,a0
   10c50:	fef42623          	sw	a5,-20(s0)
   10c54:	fec42783          	lw	a5,-20(s0)
   10c58:	0007871b          	sext.w	a4,a5
   10c5c:	02000793          	li	a5,32
   10c60:	02f70263          	beq	a4,a5,10c84 <isspace+0x44>
   10c64:	fec42783          	lw	a5,-20(s0)
   10c68:	0007871b          	sext.w	a4,a5
   10c6c:	00800793          	li	a5,8
   10c70:	00e7de63          	bge	a5,a4,10c8c <isspace+0x4c>
   10c74:	fec42783          	lw	a5,-20(s0)
   10c78:	0007871b          	sext.w	a4,a5
   10c7c:	00d00793          	li	a5,13
   10c80:	00e7c663          	blt	a5,a4,10c8c <isspace+0x4c>
   10c84:	00100793          	li	a5,1
   10c88:	0080006f          	j	10c90 <isspace+0x50>
   10c8c:	00000793          	li	a5,0
   10c90:	00078513          	mv	a0,a5
   10c94:	01813403          	ld	s0,24(sp)
   10c98:	02010113          	addi	sp,sp,32
   10c9c:	00008067          	ret

0000000000010ca0 <strtol>:
   10ca0:	fb010113          	addi	sp,sp,-80
   10ca4:	04113423          	sd	ra,72(sp)
   10ca8:	04813023          	sd	s0,64(sp)
   10cac:	05010413          	addi	s0,sp,80
   10cb0:	fca43423          	sd	a0,-56(s0)
   10cb4:	fcb43023          	sd	a1,-64(s0)
   10cb8:	00060793          	mv	a5,a2
   10cbc:	faf42e23          	sw	a5,-68(s0)
   10cc0:	fe043423          	sd	zero,-24(s0)
   10cc4:	fe042223          	sw	zero,-28(s0)
   10cc8:	fc843783          	ld	a5,-56(s0)
   10ccc:	fcf43c23          	sd	a5,-40(s0)
   10cd0:	0100006f          	j	10ce0 <strtol+0x40>
   10cd4:	fd843783          	ld	a5,-40(s0)
   10cd8:	00178793          	addi	a5,a5,1
   10cdc:	fcf43c23          	sd	a5,-40(s0)
   10ce0:	fd843783          	ld	a5,-40(s0)
   10ce4:	0007c783          	lbu	a5,0(a5)
   10ce8:	0007879b          	sext.w	a5,a5
   10cec:	00078513          	mv	a0,a5
   10cf0:	f51ff0ef          	jal	10c40 <isspace>
   10cf4:	00050793          	mv	a5,a0
   10cf8:	fc079ee3          	bnez	a5,10cd4 <strtol+0x34>
   10cfc:	fd843783          	ld	a5,-40(s0)
   10d00:	0007c783          	lbu	a5,0(a5)
   10d04:	00078713          	mv	a4,a5
   10d08:	02d00793          	li	a5,45
   10d0c:	00f71e63          	bne	a4,a5,10d28 <strtol+0x88>
   10d10:	00100793          	li	a5,1
   10d14:	fef42223          	sw	a5,-28(s0)
   10d18:	fd843783          	ld	a5,-40(s0)
   10d1c:	00178793          	addi	a5,a5,1
   10d20:	fcf43c23          	sd	a5,-40(s0)
   10d24:	0240006f          	j	10d48 <strtol+0xa8>
   10d28:	fd843783          	ld	a5,-40(s0)
   10d2c:	0007c783          	lbu	a5,0(a5)
   10d30:	00078713          	mv	a4,a5
   10d34:	02b00793          	li	a5,43
   10d38:	00f71863          	bne	a4,a5,10d48 <strtol+0xa8>
   10d3c:	fd843783          	ld	a5,-40(s0)
   10d40:	00178793          	addi	a5,a5,1
   10d44:	fcf43c23          	sd	a5,-40(s0)
   10d48:	fbc42783          	lw	a5,-68(s0)
   10d4c:	0007879b          	sext.w	a5,a5
   10d50:	06079c63          	bnez	a5,10dc8 <strtol+0x128>
   10d54:	fd843783          	ld	a5,-40(s0)
   10d58:	0007c783          	lbu	a5,0(a5)
   10d5c:	00078713          	mv	a4,a5
   10d60:	03000793          	li	a5,48
   10d64:	04f71e63          	bne	a4,a5,10dc0 <strtol+0x120>
   10d68:	fd843783          	ld	a5,-40(s0)
   10d6c:	00178793          	addi	a5,a5,1
   10d70:	fcf43c23          	sd	a5,-40(s0)
   10d74:	fd843783          	ld	a5,-40(s0)
   10d78:	0007c783          	lbu	a5,0(a5)
   10d7c:	00078713          	mv	a4,a5
   10d80:	07800793          	li	a5,120
   10d84:	00f70c63          	beq	a4,a5,10d9c <strtol+0xfc>
   10d88:	fd843783          	ld	a5,-40(s0)
   10d8c:	0007c783          	lbu	a5,0(a5)
   10d90:	00078713          	mv	a4,a5
   10d94:	05800793          	li	a5,88
   10d98:	00f71e63          	bne	a4,a5,10db4 <strtol+0x114>
   10d9c:	01000793          	li	a5,16
   10da0:	faf42e23          	sw	a5,-68(s0)
   10da4:	fd843783          	ld	a5,-40(s0)
   10da8:	00178793          	addi	a5,a5,1
   10dac:	fcf43c23          	sd	a5,-40(s0)
   10db0:	0180006f          	j	10dc8 <strtol+0x128>
   10db4:	00800793          	li	a5,8
   10db8:	faf42e23          	sw	a5,-68(s0)
   10dbc:	00c0006f          	j	10dc8 <strtol+0x128>
   10dc0:	00a00793          	li	a5,10
   10dc4:	faf42e23          	sw	a5,-68(s0)
   10dc8:	fd843783          	ld	a5,-40(s0)
   10dcc:	0007c783          	lbu	a5,0(a5)
   10dd0:	00078713          	mv	a4,a5
   10dd4:	02f00793          	li	a5,47
   10dd8:	02e7f863          	bgeu	a5,a4,10e08 <strtol+0x168>
   10ddc:	fd843783          	ld	a5,-40(s0)
   10de0:	0007c783          	lbu	a5,0(a5)
   10de4:	00078713          	mv	a4,a5
   10de8:	03900793          	li	a5,57
   10dec:	00e7ee63          	bltu	a5,a4,10e08 <strtol+0x168>
   10df0:	fd843783          	ld	a5,-40(s0)
   10df4:	0007c783          	lbu	a5,0(a5)
   10df8:	0007879b          	sext.w	a5,a5
   10dfc:	fd07879b          	addiw	a5,a5,-48
   10e00:	fcf42a23          	sw	a5,-44(s0)
   10e04:	0800006f          	j	10e84 <strtol+0x1e4>
   10e08:	fd843783          	ld	a5,-40(s0)
   10e0c:	0007c783          	lbu	a5,0(a5)
   10e10:	00078713          	mv	a4,a5
   10e14:	06000793          	li	a5,96
   10e18:	02e7f863          	bgeu	a5,a4,10e48 <strtol+0x1a8>
   10e1c:	fd843783          	ld	a5,-40(s0)
   10e20:	0007c783          	lbu	a5,0(a5)
   10e24:	00078713          	mv	a4,a5
   10e28:	07a00793          	li	a5,122
   10e2c:	00e7ee63          	bltu	a5,a4,10e48 <strtol+0x1a8>
   10e30:	fd843783          	ld	a5,-40(s0)
   10e34:	0007c783          	lbu	a5,0(a5)
   10e38:	0007879b          	sext.w	a5,a5
   10e3c:	fa97879b          	addiw	a5,a5,-87
   10e40:	fcf42a23          	sw	a5,-44(s0)
   10e44:	0400006f          	j	10e84 <strtol+0x1e4>
   10e48:	fd843783          	ld	a5,-40(s0)
   10e4c:	0007c783          	lbu	a5,0(a5)
   10e50:	00078713          	mv	a4,a5
   10e54:	04000793          	li	a5,64
   10e58:	06e7f863          	bgeu	a5,a4,10ec8 <strtol+0x228>
   10e5c:	fd843783          	ld	a5,-40(s0)
   10e60:	0007c783          	lbu	a5,0(a5)
   10e64:	00078713          	mv	a4,a5
   10e68:	05a00793          	li	a5,90
   10e6c:	04e7ee63          	bltu	a5,a4,10ec8 <strtol+0x228>
   10e70:	fd843783          	ld	a5,-40(s0)
   10e74:	0007c783          	lbu	a5,0(a5)
   10e78:	0007879b          	sext.w	a5,a5
   10e7c:	fc97879b          	addiw	a5,a5,-55
   10e80:	fcf42a23          	sw	a5,-44(s0)
   10e84:	fd442783          	lw	a5,-44(s0)
   10e88:	00078713          	mv	a4,a5
   10e8c:	fbc42783          	lw	a5,-68(s0)
   10e90:	0007071b          	sext.w	a4,a4
   10e94:	0007879b          	sext.w	a5,a5
   10e98:	02f75663          	bge	a4,a5,10ec4 <strtol+0x224>
   10e9c:	fbc42703          	lw	a4,-68(s0)
   10ea0:	fe843783          	ld	a5,-24(s0)
   10ea4:	02f70733          	mul	a4,a4,a5
   10ea8:	fd442783          	lw	a5,-44(s0)
   10eac:	00f707b3          	add	a5,a4,a5
   10eb0:	fef43423          	sd	a5,-24(s0)
   10eb4:	fd843783          	ld	a5,-40(s0)
   10eb8:	00178793          	addi	a5,a5,1
   10ebc:	fcf43c23          	sd	a5,-40(s0)
   10ec0:	f09ff06f          	j	10dc8 <strtol+0x128>
   10ec4:	00000013          	nop
   10ec8:	fc043783          	ld	a5,-64(s0)
   10ecc:	00078863          	beqz	a5,10edc <strtol+0x23c>
   10ed0:	fc043783          	ld	a5,-64(s0)
   10ed4:	fd843703          	ld	a4,-40(s0)
   10ed8:	00e7b023          	sd	a4,0(a5)
   10edc:	fe442783          	lw	a5,-28(s0)
   10ee0:	0007879b          	sext.w	a5,a5
   10ee4:	00078863          	beqz	a5,10ef4 <strtol+0x254>
   10ee8:	fe843783          	ld	a5,-24(s0)
   10eec:	40f007b3          	neg	a5,a5
   10ef0:	0080006f          	j	10ef8 <strtol+0x258>
   10ef4:	fe843783          	ld	a5,-24(s0)
   10ef8:	00078513          	mv	a0,a5
   10efc:	04813083          	ld	ra,72(sp)
   10f00:	04013403          	ld	s0,64(sp)
   10f04:	05010113          	addi	sp,sp,80
   10f08:	00008067          	ret

0000000000010f0c <puts_wo_nl>:
   10f0c:	fd010113          	addi	sp,sp,-48
   10f10:	02113423          	sd	ra,40(sp)
   10f14:	02813023          	sd	s0,32(sp)
   10f18:	03010413          	addi	s0,sp,48
   10f1c:	fca43c23          	sd	a0,-40(s0)
   10f20:	fcb43823          	sd	a1,-48(s0)
   10f24:	fd043783          	ld	a5,-48(s0)
   10f28:	00079863          	bnez	a5,10f38 <puts_wo_nl+0x2c>
   10f2c:	00001797          	auipc	a5,0x1
   10f30:	02c78793          	addi	a5,a5,44 # 11f58 <lseek+0xfc>
   10f34:	fcf43823          	sd	a5,-48(s0)
   10f38:	fd043783          	ld	a5,-48(s0)
   10f3c:	fef43423          	sd	a5,-24(s0)
   10f40:	0240006f          	j	10f64 <puts_wo_nl+0x58>
   10f44:	fe843783          	ld	a5,-24(s0)
   10f48:	00178713          	addi	a4,a5,1
   10f4c:	fee43423          	sd	a4,-24(s0)
   10f50:	0007c783          	lbu	a5,0(a5)
   10f54:	0007871b          	sext.w	a4,a5
   10f58:	fd843783          	ld	a5,-40(s0)
   10f5c:	00070513          	mv	a0,a4
   10f60:	000780e7          	jalr	a5
   10f64:	fe843783          	ld	a5,-24(s0)
   10f68:	0007c783          	lbu	a5,0(a5)
   10f6c:	fc079ce3          	bnez	a5,10f44 <puts_wo_nl+0x38>
   10f70:	fe843703          	ld	a4,-24(s0)
   10f74:	fd043783          	ld	a5,-48(s0)
   10f78:	40f707b3          	sub	a5,a4,a5
   10f7c:	0007879b          	sext.w	a5,a5
   10f80:	00078513          	mv	a0,a5
   10f84:	02813083          	ld	ra,40(sp)
   10f88:	02013403          	ld	s0,32(sp)
   10f8c:	03010113          	addi	sp,sp,48
   10f90:	00008067          	ret

0000000000010f94 <print_dec_int>:
   10f94:	f9010113          	addi	sp,sp,-112
   10f98:	06113423          	sd	ra,104(sp)
   10f9c:	06813023          	sd	s0,96(sp)
   10fa0:	07010413          	addi	s0,sp,112
   10fa4:	faa43423          	sd	a0,-88(s0)
   10fa8:	fab43023          	sd	a1,-96(s0)
   10fac:	00060793          	mv	a5,a2
   10fb0:	f8d43823          	sd	a3,-112(s0)
   10fb4:	f8f42e23          	sw	a5,-100(s0)
   10fb8:	f9c42783          	lw	a5,-100(s0)
   10fbc:	0007879b          	sext.w	a5,a5
   10fc0:	02078663          	beqz	a5,10fec <print_dec_int+0x58>
   10fc4:	fa043703          	ld	a4,-96(s0)
   10fc8:	fff00793          	li	a5,-1
   10fcc:	03f79793          	slli	a5,a5,0x3f
   10fd0:	00f71e63          	bne	a4,a5,10fec <print_dec_int+0x58>
   10fd4:	00001597          	auipc	a1,0x1
   10fd8:	f8c58593          	addi	a1,a1,-116 # 11f60 <lseek+0x104>
   10fdc:	fa843503          	ld	a0,-88(s0)
   10fe0:	f2dff0ef          	jal	10f0c <puts_wo_nl>
   10fe4:	00050793          	mv	a5,a0
   10fe8:	2940006f          	j	1127c <print_dec_int+0x2e8>
   10fec:	f9043783          	ld	a5,-112(s0)
   10ff0:	01c7a783          	lw	a5,28(a5)
   10ff4:	00079a63          	bnez	a5,11008 <print_dec_int+0x74>
   10ff8:	fa043783          	ld	a5,-96(s0)
   10ffc:	00079663          	bnez	a5,11008 <print_dec_int+0x74>
   11000:	00000793          	li	a5,0
   11004:	2780006f          	j	1127c <print_dec_int+0x2e8>
   11008:	fe042623          	sw	zero,-20(s0)
   1100c:	f9c42783          	lw	a5,-100(s0)
   11010:	0007879b          	sext.w	a5,a5
   11014:	02078063          	beqz	a5,11034 <print_dec_int+0xa0>
   11018:	fa043783          	ld	a5,-96(s0)
   1101c:	0007dc63          	bgez	a5,11034 <print_dec_int+0xa0>
   11020:	00100793          	li	a5,1
   11024:	fef42623          	sw	a5,-20(s0)
   11028:	fa043783          	ld	a5,-96(s0)
   1102c:	40f007b3          	neg	a5,a5
   11030:	faf43023          	sd	a5,-96(s0)
   11034:	fe042423          	sw	zero,-24(s0)
   11038:	f9c42783          	lw	a5,-100(s0)
   1103c:	0007879b          	sext.w	a5,a5
   11040:	02078863          	beqz	a5,11070 <print_dec_int+0xdc>
   11044:	fec42783          	lw	a5,-20(s0)
   11048:	0007879b          	sext.w	a5,a5
   1104c:	00079e63          	bnez	a5,11068 <print_dec_int+0xd4>
   11050:	f9043783          	ld	a5,-112(s0)
   11054:	0147a783          	lw	a5,20(a5)
   11058:	00079863          	bnez	a5,11068 <print_dec_int+0xd4>
   1105c:	f9043783          	ld	a5,-112(s0)
   11060:	0107a783          	lw	a5,16(a5)
   11064:	00078663          	beqz	a5,11070 <print_dec_int+0xdc>
   11068:	00100793          	li	a5,1
   1106c:	0080006f          	j	11074 <print_dec_int+0xe0>
   11070:	00000793          	li	a5,0
   11074:	fcf42a23          	sw	a5,-44(s0)
   11078:	fa043703          	ld	a4,-96(s0)
   1107c:	00a00793          	li	a5,10
   11080:	02f777b3          	remu	a5,a4,a5
   11084:	0ff7f713          	zext.b	a4,a5
   11088:	fe842783          	lw	a5,-24(s0)
   1108c:	0017869b          	addiw	a3,a5,1
   11090:	fed42423          	sw	a3,-24(s0)
   11094:	0307071b          	addiw	a4,a4,48
   11098:	0ff77713          	zext.b	a4,a4
   1109c:	ff078793          	addi	a5,a5,-16
   110a0:	008787b3          	add	a5,a5,s0
   110a4:	fce78423          	sb	a4,-56(a5)
   110a8:	fa043703          	ld	a4,-96(s0)
   110ac:	00a00793          	li	a5,10
   110b0:	02f757b3          	divu	a5,a4,a5
   110b4:	faf43023          	sd	a5,-96(s0)
   110b8:	fa043783          	ld	a5,-96(s0)
   110bc:	fa079ee3          	bnez	a5,11078 <print_dec_int+0xe4>
   110c0:	f9043783          	ld	a5,-112(s0)
   110c4:	01c7a783          	lw	a5,28(a5)
   110c8:	00078713          	mv	a4,a5
   110cc:	fff00793          	li	a5,-1
   110d0:	02f71063          	bne	a4,a5,110f0 <print_dec_int+0x15c>
   110d4:	f9043783          	ld	a5,-112(s0)
   110d8:	00c7a783          	lw	a5,12(a5)
   110dc:	00078a63          	beqz	a5,110f0 <print_dec_int+0x15c>
   110e0:	f9043783          	ld	a5,-112(s0)
   110e4:	0187a703          	lw	a4,24(a5)
   110e8:	f9043783          	ld	a5,-112(s0)
   110ec:	00e7ae23          	sw	a4,28(a5)
   110f0:	fe042223          	sw	zero,-28(s0)
   110f4:	f9043783          	ld	a5,-112(s0)
   110f8:	0187a703          	lw	a4,24(a5)
   110fc:	fe842783          	lw	a5,-24(s0)
   11100:	fcf42823          	sw	a5,-48(s0)
   11104:	f9043783          	ld	a5,-112(s0)
   11108:	01c7a783          	lw	a5,28(a5)
   1110c:	fcf42623          	sw	a5,-52(s0)
   11110:	fd042783          	lw	a5,-48(s0)
   11114:	00078593          	mv	a1,a5
   11118:	fcc42783          	lw	a5,-52(s0)
   1111c:	00078613          	mv	a2,a5
   11120:	0006069b          	sext.w	a3,a2
   11124:	0005879b          	sext.w	a5,a1
   11128:	00f6d463          	bge	a3,a5,11130 <print_dec_int+0x19c>
   1112c:	00058613          	mv	a2,a1
   11130:	0006079b          	sext.w	a5,a2
   11134:	40f707bb          	subw	a5,a4,a5
   11138:	0007879b          	sext.w	a5,a5
   1113c:	0007879b          	sext.w	a5,a5
   11140:	fd442703          	lw	a4,-44(s0)
   11144:	40e787bb          	subw	a5,a5,a4
   11148:	0007879b          	sext.w	a5,a5
   1114c:	fef42023          	sw	a5,-32(s0)
   11150:	0280006f          	j	11178 <print_dec_int+0x1e4>
   11154:	fa843783          	ld	a5,-88(s0)
   11158:	02000513          	li	a0,32
   1115c:	000780e7          	jalr	a5
   11160:	fe442783          	lw	a5,-28(s0)
   11164:	0017879b          	addiw	a5,a5,1
   11168:	fef42223          	sw	a5,-28(s0)
   1116c:	fe042783          	lw	a5,-32(s0)
   11170:	fff7879b          	addiw	a5,a5,-1
   11174:	fef42023          	sw	a5,-32(s0)
   11178:	fe042783          	lw	a5,-32(s0)
   1117c:	0007879b          	sext.w	a5,a5
   11180:	fcf04ae3          	bgtz	a5,11154 <print_dec_int+0x1c0>
   11184:	fd442783          	lw	a5,-44(s0)
   11188:	0007879b          	sext.w	a5,a5
   1118c:	04078463          	beqz	a5,111d4 <print_dec_int+0x240>
   11190:	fec42783          	lw	a5,-20(s0)
   11194:	0007879b          	sext.w	a5,a5
   11198:	02079063          	bnez	a5,111b8 <print_dec_int+0x224>
   1119c:	f9043783          	ld	a5,-112(s0)
   111a0:	0147a783          	lw	a5,20(a5)
   111a4:	00078663          	beqz	a5,111b0 <print_dec_int+0x21c>
   111a8:	02b00793          	li	a5,43
   111ac:	0100006f          	j	111bc <print_dec_int+0x228>
   111b0:	02000793          	li	a5,32
   111b4:	0080006f          	j	111bc <print_dec_int+0x228>
   111b8:	02d00793          	li	a5,45
   111bc:	fa843703          	ld	a4,-88(s0)
   111c0:	00078513          	mv	a0,a5
   111c4:	000700e7          	jalr	a4
   111c8:	fe442783          	lw	a5,-28(s0)
   111cc:	0017879b          	addiw	a5,a5,1
   111d0:	fef42223          	sw	a5,-28(s0)
   111d4:	fe842783          	lw	a5,-24(s0)
   111d8:	fcf42e23          	sw	a5,-36(s0)
   111dc:	0280006f          	j	11204 <print_dec_int+0x270>
   111e0:	fa843783          	ld	a5,-88(s0)
   111e4:	03000513          	li	a0,48
   111e8:	000780e7          	jalr	a5
   111ec:	fe442783          	lw	a5,-28(s0)
   111f0:	0017879b          	addiw	a5,a5,1
   111f4:	fef42223          	sw	a5,-28(s0)
   111f8:	fdc42783          	lw	a5,-36(s0)
   111fc:	0017879b          	addiw	a5,a5,1
   11200:	fcf42e23          	sw	a5,-36(s0)
   11204:	f9043783          	ld	a5,-112(s0)
   11208:	01c7a783          	lw	a5,28(a5)
   1120c:	0007879b          	sext.w	a5,a5
   11210:	fd442703          	lw	a4,-44(s0)
   11214:	40e787bb          	subw	a5,a5,a4
   11218:	0007871b          	sext.w	a4,a5
   1121c:	fdc42783          	lw	a5,-36(s0)
   11220:	fce7e0e3          	bltu	a5,a4,111e0 <print_dec_int+0x24c>
   11224:	fe842783          	lw	a5,-24(s0)
   11228:	fff7879b          	addiw	a5,a5,-1
   1122c:	fcf42c23          	sw	a5,-40(s0)
   11230:	03c0006f          	j	1126c <print_dec_int+0x2d8>
   11234:	fd842783          	lw	a5,-40(s0)
   11238:	ff078793          	addi	a5,a5,-16
   1123c:	008787b3          	add	a5,a5,s0
   11240:	fc87c783          	lbu	a5,-56(a5)
   11244:	0007871b          	sext.w	a4,a5
   11248:	fa843783          	ld	a5,-88(s0)
   1124c:	00070513          	mv	a0,a4
   11250:	000780e7          	jalr	a5
   11254:	fe442783          	lw	a5,-28(s0)
   11258:	0017879b          	addiw	a5,a5,1
   1125c:	fef42223          	sw	a5,-28(s0)
   11260:	fd842783          	lw	a5,-40(s0)
   11264:	fff7879b          	addiw	a5,a5,-1
   11268:	fcf42c23          	sw	a5,-40(s0)
   1126c:	fd842783          	lw	a5,-40(s0)
   11270:	0007879b          	sext.w	a5,a5
   11274:	fc07d0e3          	bgez	a5,11234 <print_dec_int+0x2a0>
   11278:	fe442783          	lw	a5,-28(s0)
   1127c:	00078513          	mv	a0,a5
   11280:	06813083          	ld	ra,104(sp)
   11284:	06013403          	ld	s0,96(sp)
   11288:	07010113          	addi	sp,sp,112
   1128c:	00008067          	ret

0000000000011290 <vprintfmt>:
   11290:	f2010113          	addi	sp,sp,-224
   11294:	0c113c23          	sd	ra,216(sp)
   11298:	0c813823          	sd	s0,208(sp)
   1129c:	0e010413          	addi	s0,sp,224
   112a0:	f2a43c23          	sd	a0,-200(s0)
   112a4:	f2b43823          	sd	a1,-208(s0)
   112a8:	f2c43423          	sd	a2,-216(s0)
   112ac:	f6043823          	sd	zero,-144(s0)
   112b0:	f6043c23          	sd	zero,-136(s0)
   112b4:	f8043023          	sd	zero,-128(s0)
   112b8:	f8043423          	sd	zero,-120(s0)
   112bc:	fe042623          	sw	zero,-20(s0)
   112c0:	7a40006f          	j	11a64 <vprintfmt+0x7d4>
   112c4:	f7042783          	lw	a5,-144(s0)
   112c8:	72078a63          	beqz	a5,119fc <vprintfmt+0x76c>
   112cc:	f3043783          	ld	a5,-208(s0)
   112d0:	0007c783          	lbu	a5,0(a5)
   112d4:	00078713          	mv	a4,a5
   112d8:	02300793          	li	a5,35
   112dc:	00f71863          	bne	a4,a5,112ec <vprintfmt+0x5c>
   112e0:	00100793          	li	a5,1
   112e4:	f6f42c23          	sw	a5,-136(s0)
   112e8:	7700006f          	j	11a58 <vprintfmt+0x7c8>
   112ec:	f3043783          	ld	a5,-208(s0)
   112f0:	0007c783          	lbu	a5,0(a5)
   112f4:	00078713          	mv	a4,a5
   112f8:	03000793          	li	a5,48
   112fc:	00f71863          	bne	a4,a5,1130c <vprintfmt+0x7c>
   11300:	00100793          	li	a5,1
   11304:	f6f42e23          	sw	a5,-132(s0)
   11308:	7500006f          	j	11a58 <vprintfmt+0x7c8>
   1130c:	f3043783          	ld	a5,-208(s0)
   11310:	0007c783          	lbu	a5,0(a5)
   11314:	00078713          	mv	a4,a5
   11318:	06c00793          	li	a5,108
   1131c:	04f70063          	beq	a4,a5,1135c <vprintfmt+0xcc>
   11320:	f3043783          	ld	a5,-208(s0)
   11324:	0007c783          	lbu	a5,0(a5)
   11328:	00078713          	mv	a4,a5
   1132c:	07a00793          	li	a5,122
   11330:	02f70663          	beq	a4,a5,1135c <vprintfmt+0xcc>
   11334:	f3043783          	ld	a5,-208(s0)
   11338:	0007c783          	lbu	a5,0(a5)
   1133c:	00078713          	mv	a4,a5
   11340:	07400793          	li	a5,116
   11344:	00f70c63          	beq	a4,a5,1135c <vprintfmt+0xcc>
   11348:	f3043783          	ld	a5,-208(s0)
   1134c:	0007c783          	lbu	a5,0(a5)
   11350:	00078713          	mv	a4,a5
   11354:	06a00793          	li	a5,106
   11358:	00f71863          	bne	a4,a5,11368 <vprintfmt+0xd8>
   1135c:	00100793          	li	a5,1
   11360:	f6f42a23          	sw	a5,-140(s0)
   11364:	6f40006f          	j	11a58 <vprintfmt+0x7c8>
   11368:	f3043783          	ld	a5,-208(s0)
   1136c:	0007c783          	lbu	a5,0(a5)
   11370:	00078713          	mv	a4,a5
   11374:	02b00793          	li	a5,43
   11378:	00f71863          	bne	a4,a5,11388 <vprintfmt+0xf8>
   1137c:	00100793          	li	a5,1
   11380:	f8f42223          	sw	a5,-124(s0)
   11384:	6d40006f          	j	11a58 <vprintfmt+0x7c8>
   11388:	f3043783          	ld	a5,-208(s0)
   1138c:	0007c783          	lbu	a5,0(a5)
   11390:	00078713          	mv	a4,a5
   11394:	02000793          	li	a5,32
   11398:	00f71863          	bne	a4,a5,113a8 <vprintfmt+0x118>
   1139c:	00100793          	li	a5,1
   113a0:	f8f42023          	sw	a5,-128(s0)
   113a4:	6b40006f          	j	11a58 <vprintfmt+0x7c8>
   113a8:	f3043783          	ld	a5,-208(s0)
   113ac:	0007c783          	lbu	a5,0(a5)
   113b0:	00078713          	mv	a4,a5
   113b4:	02a00793          	li	a5,42
   113b8:	00f71e63          	bne	a4,a5,113d4 <vprintfmt+0x144>
   113bc:	f2843783          	ld	a5,-216(s0)
   113c0:	00878713          	addi	a4,a5,8
   113c4:	f2e43423          	sd	a4,-216(s0)
   113c8:	0007a783          	lw	a5,0(a5)
   113cc:	f8f42423          	sw	a5,-120(s0)
   113d0:	6880006f          	j	11a58 <vprintfmt+0x7c8>
   113d4:	f3043783          	ld	a5,-208(s0)
   113d8:	0007c783          	lbu	a5,0(a5)
   113dc:	00078713          	mv	a4,a5
   113e0:	03000793          	li	a5,48
   113e4:	04e7f663          	bgeu	a5,a4,11430 <vprintfmt+0x1a0>
   113e8:	f3043783          	ld	a5,-208(s0)
   113ec:	0007c783          	lbu	a5,0(a5)
   113f0:	00078713          	mv	a4,a5
   113f4:	03900793          	li	a5,57
   113f8:	02e7ec63          	bltu	a5,a4,11430 <vprintfmt+0x1a0>
   113fc:	f3043783          	ld	a5,-208(s0)
   11400:	f3040713          	addi	a4,s0,-208
   11404:	00a00613          	li	a2,10
   11408:	00070593          	mv	a1,a4
   1140c:	00078513          	mv	a0,a5
   11410:	891ff0ef          	jal	10ca0 <strtol>
   11414:	00050793          	mv	a5,a0
   11418:	0007879b          	sext.w	a5,a5
   1141c:	f8f42423          	sw	a5,-120(s0)
   11420:	f3043783          	ld	a5,-208(s0)
   11424:	fff78793          	addi	a5,a5,-1
   11428:	f2f43823          	sd	a5,-208(s0)
   1142c:	62c0006f          	j	11a58 <vprintfmt+0x7c8>
   11430:	f3043783          	ld	a5,-208(s0)
   11434:	0007c783          	lbu	a5,0(a5)
   11438:	00078713          	mv	a4,a5
   1143c:	02e00793          	li	a5,46
   11440:	06f71863          	bne	a4,a5,114b0 <vprintfmt+0x220>
   11444:	f3043783          	ld	a5,-208(s0)
   11448:	00178793          	addi	a5,a5,1
   1144c:	f2f43823          	sd	a5,-208(s0)
   11450:	f3043783          	ld	a5,-208(s0)
   11454:	0007c783          	lbu	a5,0(a5)
   11458:	00078713          	mv	a4,a5
   1145c:	02a00793          	li	a5,42
   11460:	00f71e63          	bne	a4,a5,1147c <vprintfmt+0x1ec>
   11464:	f2843783          	ld	a5,-216(s0)
   11468:	00878713          	addi	a4,a5,8
   1146c:	f2e43423          	sd	a4,-216(s0)
   11470:	0007a783          	lw	a5,0(a5)
   11474:	f8f42623          	sw	a5,-116(s0)
   11478:	5e00006f          	j	11a58 <vprintfmt+0x7c8>
   1147c:	f3043783          	ld	a5,-208(s0)
   11480:	f3040713          	addi	a4,s0,-208
   11484:	00a00613          	li	a2,10
   11488:	00070593          	mv	a1,a4
   1148c:	00078513          	mv	a0,a5
   11490:	811ff0ef          	jal	10ca0 <strtol>
   11494:	00050793          	mv	a5,a0
   11498:	0007879b          	sext.w	a5,a5
   1149c:	f8f42623          	sw	a5,-116(s0)
   114a0:	f3043783          	ld	a5,-208(s0)
   114a4:	fff78793          	addi	a5,a5,-1
   114a8:	f2f43823          	sd	a5,-208(s0)
   114ac:	5ac0006f          	j	11a58 <vprintfmt+0x7c8>
   114b0:	f3043783          	ld	a5,-208(s0)
   114b4:	0007c783          	lbu	a5,0(a5)
   114b8:	00078713          	mv	a4,a5
   114bc:	07800793          	li	a5,120
   114c0:	02f70663          	beq	a4,a5,114ec <vprintfmt+0x25c>
   114c4:	f3043783          	ld	a5,-208(s0)
   114c8:	0007c783          	lbu	a5,0(a5)
   114cc:	00078713          	mv	a4,a5
   114d0:	05800793          	li	a5,88
   114d4:	00f70c63          	beq	a4,a5,114ec <vprintfmt+0x25c>
   114d8:	f3043783          	ld	a5,-208(s0)
   114dc:	0007c783          	lbu	a5,0(a5)
   114e0:	00078713          	mv	a4,a5
   114e4:	07000793          	li	a5,112
   114e8:	2ef71c63          	bne	a4,a5,117e0 <vprintfmt+0x550>
   114ec:	f3043783          	ld	a5,-208(s0)
   114f0:	0007c783          	lbu	a5,0(a5)
   114f4:	00078713          	mv	a4,a5
   114f8:	07000793          	li	a5,112
   114fc:	00f70663          	beq	a4,a5,11508 <vprintfmt+0x278>
   11500:	f7442783          	lw	a5,-140(s0)
   11504:	00078663          	beqz	a5,11510 <vprintfmt+0x280>
   11508:	00100793          	li	a5,1
   1150c:	0080006f          	j	11514 <vprintfmt+0x284>
   11510:	00000793          	li	a5,0
   11514:	faf42223          	sw	a5,-92(s0)
   11518:	fa442783          	lw	a5,-92(s0)
   1151c:	0007879b          	sext.w	a5,a5
   11520:	00078c63          	beqz	a5,11538 <vprintfmt+0x2a8>
   11524:	f2843783          	ld	a5,-216(s0)
   11528:	00878713          	addi	a4,a5,8
   1152c:	f2e43423          	sd	a4,-216(s0)
   11530:	0007b783          	ld	a5,0(a5)
   11534:	01c0006f          	j	11550 <vprintfmt+0x2c0>
   11538:	f2843783          	ld	a5,-216(s0)
   1153c:	00878713          	addi	a4,a5,8
   11540:	f2e43423          	sd	a4,-216(s0)
   11544:	0007a783          	lw	a5,0(a5)
   11548:	02079793          	slli	a5,a5,0x20
   1154c:	0207d793          	srli	a5,a5,0x20
   11550:	fef43023          	sd	a5,-32(s0)
   11554:	f8c42783          	lw	a5,-116(s0)
   11558:	02079463          	bnez	a5,11580 <vprintfmt+0x2f0>
   1155c:	fe043783          	ld	a5,-32(s0)
   11560:	02079063          	bnez	a5,11580 <vprintfmt+0x2f0>
   11564:	f3043783          	ld	a5,-208(s0)
   11568:	0007c783          	lbu	a5,0(a5)
   1156c:	00078713          	mv	a4,a5
   11570:	07000793          	li	a5,112
   11574:	00f70663          	beq	a4,a5,11580 <vprintfmt+0x2f0>
   11578:	f6042823          	sw	zero,-144(s0)
   1157c:	4dc0006f          	j	11a58 <vprintfmt+0x7c8>
   11580:	f3043783          	ld	a5,-208(s0)
   11584:	0007c783          	lbu	a5,0(a5)
   11588:	00078713          	mv	a4,a5
   1158c:	07000793          	li	a5,112
   11590:	00f70a63          	beq	a4,a5,115a4 <vprintfmt+0x314>
   11594:	f7842783          	lw	a5,-136(s0)
   11598:	00078a63          	beqz	a5,115ac <vprintfmt+0x31c>
   1159c:	fe043783          	ld	a5,-32(s0)
   115a0:	00078663          	beqz	a5,115ac <vprintfmt+0x31c>
   115a4:	00100793          	li	a5,1
   115a8:	0080006f          	j	115b0 <vprintfmt+0x320>
   115ac:	00000793          	li	a5,0
   115b0:	faf42023          	sw	a5,-96(s0)
   115b4:	fc042e23          	sw	zero,-36(s0)
   115b8:	f3043783          	ld	a5,-208(s0)
   115bc:	0007c783          	lbu	a5,0(a5)
   115c0:	00078713          	mv	a4,a5
   115c4:	05800793          	li	a5,88
   115c8:	00f71863          	bne	a4,a5,115d8 <vprintfmt+0x348>
   115cc:	00001797          	auipc	a5,0x1
   115d0:	9ac78793          	addi	a5,a5,-1620 # 11f78 <upperxdigits.1>
   115d4:	00c0006f          	j	115e0 <vprintfmt+0x350>
   115d8:	00001797          	auipc	a5,0x1
   115dc:	9b878793          	addi	a5,a5,-1608 # 11f90 <lowerxdigits.0>
   115e0:	f8f43c23          	sd	a5,-104(s0)
   115e4:	fe043783          	ld	a5,-32(s0)
   115e8:	00f7f793          	andi	a5,a5,15
   115ec:	f9843703          	ld	a4,-104(s0)
   115f0:	00f70733          	add	a4,a4,a5
   115f4:	fdc42783          	lw	a5,-36(s0)
   115f8:	0017869b          	addiw	a3,a5,1
   115fc:	fcd42e23          	sw	a3,-36(s0)
   11600:	00074703          	lbu	a4,0(a4)
   11604:	ff078793          	addi	a5,a5,-16
   11608:	008787b3          	add	a5,a5,s0
   1160c:	f6e78823          	sb	a4,-144(a5)
   11610:	fe043783          	ld	a5,-32(s0)
   11614:	0047d793          	srli	a5,a5,0x4
   11618:	fef43023          	sd	a5,-32(s0)
   1161c:	fe043783          	ld	a5,-32(s0)
   11620:	fc0792e3          	bnez	a5,115e4 <vprintfmt+0x354>
   11624:	f8c42783          	lw	a5,-116(s0)
   11628:	00078713          	mv	a4,a5
   1162c:	fff00793          	li	a5,-1
   11630:	02f71863          	bne	a4,a5,11660 <vprintfmt+0x3d0>
   11634:	f7c42783          	lw	a5,-132(s0)
   11638:	02078463          	beqz	a5,11660 <vprintfmt+0x3d0>
   1163c:	f8842783          	lw	a5,-120(s0)
   11640:	0007871b          	sext.w	a4,a5
   11644:	fa042783          	lw	a5,-96(s0)
   11648:	0017979b          	slliw	a5,a5,0x1
   1164c:	0007879b          	sext.w	a5,a5
   11650:	40f707bb          	subw	a5,a4,a5
   11654:	0007879b          	sext.w	a5,a5
   11658:	0007879b          	sext.w	a5,a5
   1165c:	f8f42623          	sw	a5,-116(s0)
   11660:	f8842783          	lw	a5,-120(s0)
   11664:	0007871b          	sext.w	a4,a5
   11668:	fa042783          	lw	a5,-96(s0)
   1166c:	0017979b          	slliw	a5,a5,0x1
   11670:	0007879b          	sext.w	a5,a5
   11674:	40f707bb          	subw	a5,a4,a5
   11678:	0007871b          	sext.w	a4,a5
   1167c:	fdc42783          	lw	a5,-36(s0)
   11680:	f8f42a23          	sw	a5,-108(s0)
   11684:	f8c42783          	lw	a5,-116(s0)
   11688:	f8f42823          	sw	a5,-112(s0)
   1168c:	f9442783          	lw	a5,-108(s0)
   11690:	00078593          	mv	a1,a5
   11694:	f9042783          	lw	a5,-112(s0)
   11698:	00078613          	mv	a2,a5
   1169c:	0006069b          	sext.w	a3,a2
   116a0:	0005879b          	sext.w	a5,a1
   116a4:	00f6d463          	bge	a3,a5,116ac <vprintfmt+0x41c>
   116a8:	00058613          	mv	a2,a1
   116ac:	0006079b          	sext.w	a5,a2
   116b0:	0007879b          	sext.w	a5,a5
   116b4:	40f707bb          	subw	a5,a4,a5
   116b8:	0007879b          	sext.w	a5,a5
   116bc:	fcf42c23          	sw	a5,-40(s0)
   116c0:	0280006f          	j	116e8 <vprintfmt+0x458>
   116c4:	f3843783          	ld	a5,-200(s0)
   116c8:	02000513          	li	a0,32
   116cc:	000780e7          	jalr	a5
   116d0:	fec42783          	lw	a5,-20(s0)
   116d4:	0017879b          	addiw	a5,a5,1
   116d8:	fef42623          	sw	a5,-20(s0)
   116dc:	fd842783          	lw	a5,-40(s0)
   116e0:	fff7879b          	addiw	a5,a5,-1
   116e4:	fcf42c23          	sw	a5,-40(s0)
   116e8:	fd842783          	lw	a5,-40(s0)
   116ec:	0007879b          	sext.w	a5,a5
   116f0:	fcf04ae3          	bgtz	a5,116c4 <vprintfmt+0x434>
   116f4:	fa042783          	lw	a5,-96(s0)
   116f8:	0007879b          	sext.w	a5,a5
   116fc:	04078463          	beqz	a5,11744 <vprintfmt+0x4b4>
   11700:	f3843783          	ld	a5,-200(s0)
   11704:	03000513          	li	a0,48
   11708:	000780e7          	jalr	a5
   1170c:	f3043783          	ld	a5,-208(s0)
   11710:	0007c783          	lbu	a5,0(a5)
   11714:	00078713          	mv	a4,a5
   11718:	05800793          	li	a5,88
   1171c:	00f71663          	bne	a4,a5,11728 <vprintfmt+0x498>
   11720:	05800793          	li	a5,88
   11724:	0080006f          	j	1172c <vprintfmt+0x49c>
   11728:	07800793          	li	a5,120
   1172c:	f3843703          	ld	a4,-200(s0)
   11730:	00078513          	mv	a0,a5
   11734:	000700e7          	jalr	a4
   11738:	fec42783          	lw	a5,-20(s0)
   1173c:	0027879b          	addiw	a5,a5,2
   11740:	fef42623          	sw	a5,-20(s0)
   11744:	fdc42783          	lw	a5,-36(s0)
   11748:	fcf42a23          	sw	a5,-44(s0)
   1174c:	0280006f          	j	11774 <vprintfmt+0x4e4>
   11750:	f3843783          	ld	a5,-200(s0)
   11754:	03000513          	li	a0,48
   11758:	000780e7          	jalr	a5
   1175c:	fec42783          	lw	a5,-20(s0)
   11760:	0017879b          	addiw	a5,a5,1
   11764:	fef42623          	sw	a5,-20(s0)
   11768:	fd442783          	lw	a5,-44(s0)
   1176c:	0017879b          	addiw	a5,a5,1
   11770:	fcf42a23          	sw	a5,-44(s0)
   11774:	f8c42703          	lw	a4,-116(s0)
   11778:	fd442783          	lw	a5,-44(s0)
   1177c:	0007879b          	sext.w	a5,a5
   11780:	fce7c8e3          	blt	a5,a4,11750 <vprintfmt+0x4c0>
   11784:	fdc42783          	lw	a5,-36(s0)
   11788:	fff7879b          	addiw	a5,a5,-1
   1178c:	fcf42823          	sw	a5,-48(s0)
   11790:	03c0006f          	j	117cc <vprintfmt+0x53c>
   11794:	fd042783          	lw	a5,-48(s0)
   11798:	ff078793          	addi	a5,a5,-16
   1179c:	008787b3          	add	a5,a5,s0
   117a0:	f707c783          	lbu	a5,-144(a5)
   117a4:	0007871b          	sext.w	a4,a5
   117a8:	f3843783          	ld	a5,-200(s0)
   117ac:	00070513          	mv	a0,a4
   117b0:	000780e7          	jalr	a5
   117b4:	fec42783          	lw	a5,-20(s0)
   117b8:	0017879b          	addiw	a5,a5,1
   117bc:	fef42623          	sw	a5,-20(s0)
   117c0:	fd042783          	lw	a5,-48(s0)
   117c4:	fff7879b          	addiw	a5,a5,-1
   117c8:	fcf42823          	sw	a5,-48(s0)
   117cc:	fd042783          	lw	a5,-48(s0)
   117d0:	0007879b          	sext.w	a5,a5
   117d4:	fc07d0e3          	bgez	a5,11794 <vprintfmt+0x504>
   117d8:	f6042823          	sw	zero,-144(s0)
   117dc:	27c0006f          	j	11a58 <vprintfmt+0x7c8>
   117e0:	f3043783          	ld	a5,-208(s0)
   117e4:	0007c783          	lbu	a5,0(a5)
   117e8:	00078713          	mv	a4,a5
   117ec:	06400793          	li	a5,100
   117f0:	02f70663          	beq	a4,a5,1181c <vprintfmt+0x58c>
   117f4:	f3043783          	ld	a5,-208(s0)
   117f8:	0007c783          	lbu	a5,0(a5)
   117fc:	00078713          	mv	a4,a5
   11800:	06900793          	li	a5,105
   11804:	00f70c63          	beq	a4,a5,1181c <vprintfmt+0x58c>
   11808:	f3043783          	ld	a5,-208(s0)
   1180c:	0007c783          	lbu	a5,0(a5)
   11810:	00078713          	mv	a4,a5
   11814:	07500793          	li	a5,117
   11818:	08f71263          	bne	a4,a5,1189c <vprintfmt+0x60c>
   1181c:	f7442783          	lw	a5,-140(s0)
   11820:	00078c63          	beqz	a5,11838 <vprintfmt+0x5a8>
   11824:	f2843783          	ld	a5,-216(s0)
   11828:	00878713          	addi	a4,a5,8
   1182c:	f2e43423          	sd	a4,-216(s0)
   11830:	0007b783          	ld	a5,0(a5)
   11834:	0140006f          	j	11848 <vprintfmt+0x5b8>
   11838:	f2843783          	ld	a5,-216(s0)
   1183c:	00878713          	addi	a4,a5,8
   11840:	f2e43423          	sd	a4,-216(s0)
   11844:	0007a783          	lw	a5,0(a5)
   11848:	faf43423          	sd	a5,-88(s0)
   1184c:	fa843583          	ld	a1,-88(s0)
   11850:	f3043783          	ld	a5,-208(s0)
   11854:	0007c783          	lbu	a5,0(a5)
   11858:	0007871b          	sext.w	a4,a5
   1185c:	07500793          	li	a5,117
   11860:	40f707b3          	sub	a5,a4,a5
   11864:	00f037b3          	snez	a5,a5
   11868:	0ff7f793          	zext.b	a5,a5
   1186c:	0007879b          	sext.w	a5,a5
   11870:	f7040713          	addi	a4,s0,-144
   11874:	00070693          	mv	a3,a4
   11878:	00078613          	mv	a2,a5
   1187c:	f3843503          	ld	a0,-200(s0)
   11880:	f14ff0ef          	jal	10f94 <print_dec_int>
   11884:	00050793          	mv	a5,a0
   11888:	fec42703          	lw	a4,-20(s0)
   1188c:	00f707bb          	addw	a5,a4,a5
   11890:	fef42623          	sw	a5,-20(s0)
   11894:	f6042823          	sw	zero,-144(s0)
   11898:	1c00006f          	j	11a58 <vprintfmt+0x7c8>
   1189c:	f3043783          	ld	a5,-208(s0)
   118a0:	0007c783          	lbu	a5,0(a5)
   118a4:	00078713          	mv	a4,a5
   118a8:	06e00793          	li	a5,110
   118ac:	04f71c63          	bne	a4,a5,11904 <vprintfmt+0x674>
   118b0:	f7442783          	lw	a5,-140(s0)
   118b4:	02078463          	beqz	a5,118dc <vprintfmt+0x64c>
   118b8:	f2843783          	ld	a5,-216(s0)
   118bc:	00878713          	addi	a4,a5,8
   118c0:	f2e43423          	sd	a4,-216(s0)
   118c4:	0007b783          	ld	a5,0(a5)
   118c8:	faf43823          	sd	a5,-80(s0)
   118cc:	fec42703          	lw	a4,-20(s0)
   118d0:	fb043783          	ld	a5,-80(s0)
   118d4:	00e7b023          	sd	a4,0(a5)
   118d8:	0240006f          	j	118fc <vprintfmt+0x66c>
   118dc:	f2843783          	ld	a5,-216(s0)
   118e0:	00878713          	addi	a4,a5,8
   118e4:	f2e43423          	sd	a4,-216(s0)
   118e8:	0007b783          	ld	a5,0(a5)
   118ec:	faf43c23          	sd	a5,-72(s0)
   118f0:	fb843783          	ld	a5,-72(s0)
   118f4:	fec42703          	lw	a4,-20(s0)
   118f8:	00e7a023          	sw	a4,0(a5)
   118fc:	f6042823          	sw	zero,-144(s0)
   11900:	1580006f          	j	11a58 <vprintfmt+0x7c8>
   11904:	f3043783          	ld	a5,-208(s0)
   11908:	0007c783          	lbu	a5,0(a5)
   1190c:	00078713          	mv	a4,a5
   11910:	07300793          	li	a5,115
   11914:	02f71e63          	bne	a4,a5,11950 <vprintfmt+0x6c0>
   11918:	f2843783          	ld	a5,-216(s0)
   1191c:	00878713          	addi	a4,a5,8
   11920:	f2e43423          	sd	a4,-216(s0)
   11924:	0007b783          	ld	a5,0(a5)
   11928:	fcf43023          	sd	a5,-64(s0)
   1192c:	fc043583          	ld	a1,-64(s0)
   11930:	f3843503          	ld	a0,-200(s0)
   11934:	dd8ff0ef          	jal	10f0c <puts_wo_nl>
   11938:	00050793          	mv	a5,a0
   1193c:	fec42703          	lw	a4,-20(s0)
   11940:	00f707bb          	addw	a5,a4,a5
   11944:	fef42623          	sw	a5,-20(s0)
   11948:	f6042823          	sw	zero,-144(s0)
   1194c:	10c0006f          	j	11a58 <vprintfmt+0x7c8>
   11950:	f3043783          	ld	a5,-208(s0)
   11954:	0007c783          	lbu	a5,0(a5)
   11958:	00078713          	mv	a4,a5
   1195c:	06300793          	li	a5,99
   11960:	02f71e63          	bne	a4,a5,1199c <vprintfmt+0x70c>
   11964:	f2843783          	ld	a5,-216(s0)
   11968:	00878713          	addi	a4,a5,8
   1196c:	f2e43423          	sd	a4,-216(s0)
   11970:	0007a783          	lw	a5,0(a5)
   11974:	fcf42623          	sw	a5,-52(s0)
   11978:	fcc42703          	lw	a4,-52(s0)
   1197c:	f3843783          	ld	a5,-200(s0)
   11980:	00070513          	mv	a0,a4
   11984:	000780e7          	jalr	a5
   11988:	fec42783          	lw	a5,-20(s0)
   1198c:	0017879b          	addiw	a5,a5,1
   11990:	fef42623          	sw	a5,-20(s0)
   11994:	f6042823          	sw	zero,-144(s0)
   11998:	0c00006f          	j	11a58 <vprintfmt+0x7c8>
   1199c:	f3043783          	ld	a5,-208(s0)
   119a0:	0007c783          	lbu	a5,0(a5)
   119a4:	00078713          	mv	a4,a5
   119a8:	02500793          	li	a5,37
   119ac:	02f71263          	bne	a4,a5,119d0 <vprintfmt+0x740>
   119b0:	f3843783          	ld	a5,-200(s0)
   119b4:	02500513          	li	a0,37
   119b8:	000780e7          	jalr	a5
   119bc:	fec42783          	lw	a5,-20(s0)
   119c0:	0017879b          	addiw	a5,a5,1
   119c4:	fef42623          	sw	a5,-20(s0)
   119c8:	f6042823          	sw	zero,-144(s0)
   119cc:	08c0006f          	j	11a58 <vprintfmt+0x7c8>
   119d0:	f3043783          	ld	a5,-208(s0)
   119d4:	0007c783          	lbu	a5,0(a5)
   119d8:	0007871b          	sext.w	a4,a5
   119dc:	f3843783          	ld	a5,-200(s0)
   119e0:	00070513          	mv	a0,a4
   119e4:	000780e7          	jalr	a5
   119e8:	fec42783          	lw	a5,-20(s0)
   119ec:	0017879b          	addiw	a5,a5,1
   119f0:	fef42623          	sw	a5,-20(s0)
   119f4:	f6042823          	sw	zero,-144(s0)
   119f8:	0600006f          	j	11a58 <vprintfmt+0x7c8>
   119fc:	f3043783          	ld	a5,-208(s0)
   11a00:	0007c783          	lbu	a5,0(a5)
   11a04:	00078713          	mv	a4,a5
   11a08:	02500793          	li	a5,37
   11a0c:	02f71463          	bne	a4,a5,11a34 <vprintfmt+0x7a4>
   11a10:	f6043823          	sd	zero,-144(s0)
   11a14:	f6043c23          	sd	zero,-136(s0)
   11a18:	f8043023          	sd	zero,-128(s0)
   11a1c:	f8043423          	sd	zero,-120(s0)
   11a20:	00100793          	li	a5,1
   11a24:	f6f42823          	sw	a5,-144(s0)
   11a28:	fff00793          	li	a5,-1
   11a2c:	f8f42623          	sw	a5,-116(s0)
   11a30:	0280006f          	j	11a58 <vprintfmt+0x7c8>
   11a34:	f3043783          	ld	a5,-208(s0)
   11a38:	0007c783          	lbu	a5,0(a5)
   11a3c:	0007871b          	sext.w	a4,a5
   11a40:	f3843783          	ld	a5,-200(s0)
   11a44:	00070513          	mv	a0,a4
   11a48:	000780e7          	jalr	a5
   11a4c:	fec42783          	lw	a5,-20(s0)
   11a50:	0017879b          	addiw	a5,a5,1
   11a54:	fef42623          	sw	a5,-20(s0)
   11a58:	f3043783          	ld	a5,-208(s0)
   11a5c:	00178793          	addi	a5,a5,1
   11a60:	f2f43823          	sd	a5,-208(s0)
   11a64:	f3043783          	ld	a5,-208(s0)
   11a68:	0007c783          	lbu	a5,0(a5)
   11a6c:	84079ce3          	bnez	a5,112c4 <vprintfmt+0x34>
   11a70:	fec42783          	lw	a5,-20(s0)
   11a74:	00078513          	mv	a0,a5
   11a78:	0d813083          	ld	ra,216(sp)
   11a7c:	0d013403          	ld	s0,208(sp)
   11a80:	0e010113          	addi	sp,sp,224
   11a84:	00008067          	ret

0000000000011a88 <printf>:
   11a88:	f8010113          	addi	sp,sp,-128
   11a8c:	02113c23          	sd	ra,56(sp)
   11a90:	02813823          	sd	s0,48(sp)
   11a94:	04010413          	addi	s0,sp,64
   11a98:	fca43423          	sd	a0,-56(s0)
   11a9c:	00b43423          	sd	a1,8(s0)
   11aa0:	00c43823          	sd	a2,16(s0)
   11aa4:	00d43c23          	sd	a3,24(s0)
   11aa8:	02e43023          	sd	a4,32(s0)
   11aac:	02f43423          	sd	a5,40(s0)
   11ab0:	03043823          	sd	a6,48(s0)
   11ab4:	03143c23          	sd	a7,56(s0)
   11ab8:	fe042623          	sw	zero,-20(s0)
   11abc:	04040793          	addi	a5,s0,64
   11ac0:	fcf43023          	sd	a5,-64(s0)
   11ac4:	fc043783          	ld	a5,-64(s0)
   11ac8:	fc878793          	addi	a5,a5,-56
   11acc:	fcf43823          	sd	a5,-48(s0)
   11ad0:	fd043783          	ld	a5,-48(s0)
   11ad4:	00078613          	mv	a2,a5
   11ad8:	fc843583          	ld	a1,-56(s0)
   11adc:	fffff517          	auipc	a0,0xfffff
   11ae0:	0fc50513          	addi	a0,a0,252 # 10bd8 <putc>
   11ae4:	facff0ef          	jal	11290 <vprintfmt>
   11ae8:	00050793          	mv	a5,a0
   11aec:	fef42623          	sw	a5,-20(s0)
   11af0:	00100793          	li	a5,1
   11af4:	fef43023          	sd	a5,-32(s0)
   11af8:	00002797          	auipc	a5,0x2
   11afc:	50878793          	addi	a5,a5,1288 # 14000 <tail>
   11b00:	0007a783          	lw	a5,0(a5)
   11b04:	0017871b          	addiw	a4,a5,1
   11b08:	0007069b          	sext.w	a3,a4
   11b0c:	00002717          	auipc	a4,0x2
   11b10:	4f470713          	addi	a4,a4,1268 # 14000 <tail>
   11b14:	00d72023          	sw	a3,0(a4)
   11b18:	00002717          	auipc	a4,0x2
   11b1c:	4f070713          	addi	a4,a4,1264 # 14008 <buffer>
   11b20:	00f707b3          	add	a5,a4,a5
   11b24:	00078023          	sb	zero,0(a5)
   11b28:	00002797          	auipc	a5,0x2
   11b2c:	4d878793          	addi	a5,a5,1240 # 14000 <tail>
   11b30:	0007af03          	lw	t5,0(a5)
   11b34:	fe043e03          	ld	t3,-32(s0)
   11b38:	00002e97          	auipc	t4,0x2
   11b3c:	4d0e8e93          	addi	t4,t4,1232 # 14008 <buffer>
   11b40:	fd843783          	ld	a5,-40(s0)
   11b44:	00078313          	mv	t1,a5
   11b48:	04000893          	li	a7,64
   11b4c:	000e0513          	mv	a0,t3
   11b50:	000e8593          	mv	a1,t4
   11b54:	000f0613          	mv	a2,t5
   11b58:	00000073          	ecall
   11b5c:	00050313          	mv	t1,a0
   11b60:	fc643c23          	sd	t1,-40(s0)
   11b64:	00002797          	auipc	a5,0x2
   11b68:	49c78793          	addi	a5,a5,1180 # 14000 <tail>
   11b6c:	0007a023          	sw	zero,0(a5)
   11b70:	fec42783          	lw	a5,-20(s0)
   11b74:	00078513          	mv	a0,a5
   11b78:	03813083          	ld	ra,56(sp)
   11b7c:	03013403          	ld	s0,48(sp)
   11b80:	08010113          	addi	sp,sp,128
   11b84:	00008067          	ret

0000000000011b88 <strlen>:
   11b88:	fd010113          	addi	sp,sp,-48
   11b8c:	02813423          	sd	s0,40(sp)
   11b90:	03010413          	addi	s0,sp,48
   11b94:	fca43c23          	sd	a0,-40(s0)
   11b98:	fe043423          	sd	zero,-24(s0)
   11b9c:	0100006f          	j	11bac <strlen+0x24>
   11ba0:	fe843783          	ld	a5,-24(s0)
   11ba4:	00178793          	addi	a5,a5,1
   11ba8:	fef43423          	sd	a5,-24(s0)
   11bac:	fd843783          	ld	a5,-40(s0)
   11bb0:	00178713          	addi	a4,a5,1
   11bb4:	fce43c23          	sd	a4,-40(s0)
   11bb8:	0007c783          	lbu	a5,0(a5)
   11bbc:	fe0792e3          	bnez	a5,11ba0 <strlen+0x18>
   11bc0:	fe843783          	ld	a5,-24(s0)
   11bc4:	00078513          	mv	a0,a5
   11bc8:	02813403          	ld	s0,40(sp)
   11bcc:	03010113          	addi	sp,sp,48
   11bd0:	00008067          	ret

0000000000011bd4 <write>:
   11bd4:	fb010113          	addi	sp,sp,-80
   11bd8:	04813423          	sd	s0,72(sp)
   11bdc:	05010413          	addi	s0,sp,80
   11be0:	00050693          	mv	a3,a0
   11be4:	fcb43023          	sd	a1,-64(s0)
   11be8:	fac43c23          	sd	a2,-72(s0)
   11bec:	fcd42623          	sw	a3,-52(s0)
   11bf0:	00010693          	mv	a3,sp
   11bf4:	00068f93          	mv	t6,a3
   11bf8:	fb843683          	ld	a3,-72(s0)
   11bfc:	00168693          	addi	a3,a3,1
   11c00:	00068613          	mv	a2,a3
   11c04:	fff60613          	addi	a2,a2,-1
   11c08:	fec43023          	sd	a2,-32(s0)
   11c0c:	00068e13          	mv	t3,a3
   11c10:	00000e93          	li	t4,0
   11c14:	03de5613          	srli	a2,t3,0x3d
   11c18:	003e9893          	slli	a7,t4,0x3
   11c1c:	011668b3          	or	a7,a2,a7
   11c20:	003e1813          	slli	a6,t3,0x3
   11c24:	00068313          	mv	t1,a3
   11c28:	00000393          	li	t2,0
   11c2c:	03d35613          	srli	a2,t1,0x3d
   11c30:	00339793          	slli	a5,t2,0x3
   11c34:	00f667b3          	or	a5,a2,a5
   11c38:	00331713          	slli	a4,t1,0x3
   11c3c:	00f68793          	addi	a5,a3,15
   11c40:	0047d793          	srli	a5,a5,0x4
   11c44:	00479793          	slli	a5,a5,0x4
   11c48:	40f10133          	sub	sp,sp,a5
   11c4c:	00010793          	mv	a5,sp
   11c50:	00078793          	mv	a5,a5
   11c54:	fcf43c23          	sd	a5,-40(s0)
   11c58:	fe042623          	sw	zero,-20(s0)
   11c5c:	0300006f          	j	11c8c <write+0xb8>
   11c60:	fec42783          	lw	a5,-20(s0)
   11c64:	fc043703          	ld	a4,-64(s0)
   11c68:	00f707b3          	add	a5,a4,a5
   11c6c:	0007c703          	lbu	a4,0(a5)
   11c70:	fd843683          	ld	a3,-40(s0)
   11c74:	fec42783          	lw	a5,-20(s0)
   11c78:	00f687b3          	add	a5,a3,a5
   11c7c:	00e78023          	sb	a4,0(a5)
   11c80:	fec42783          	lw	a5,-20(s0)
   11c84:	0017879b          	addiw	a5,a5,1
   11c88:	fef42623          	sw	a5,-20(s0)
   11c8c:	fec42783          	lw	a5,-20(s0)
   11c90:	fb843703          	ld	a4,-72(s0)
   11c94:	fce7e6e3          	bltu	a5,a4,11c60 <write+0x8c>
   11c98:	fd843703          	ld	a4,-40(s0)
   11c9c:	fb843783          	ld	a5,-72(s0)
   11ca0:	00f707b3          	add	a5,a4,a5
   11ca4:	00078023          	sb	zero,0(a5)
   11ca8:	fcc42e03          	lw	t3,-52(s0)
   11cac:	fd843e83          	ld	t4,-40(s0)
   11cb0:	fb843f03          	ld	t5,-72(s0)
   11cb4:	fd043783          	ld	a5,-48(s0)
   11cb8:	00078313          	mv	t1,a5
   11cbc:	04000893          	li	a7,64
   11cc0:	000e0513          	mv	a0,t3
   11cc4:	000e8593          	mv	a1,t4
   11cc8:	000f0613          	mv	a2,t5
   11ccc:	00000073          	ecall
   11cd0:	00050313          	mv	t1,a0
   11cd4:	fc643823          	sd	t1,-48(s0)
   11cd8:	fd043783          	ld	a5,-48(s0)
   11cdc:	0007879b          	sext.w	a5,a5
   11ce0:	000f8113          	mv	sp,t6
   11ce4:	00078513          	mv	a0,a5
   11ce8:	fb040113          	addi	sp,s0,-80
   11cec:	04813403          	ld	s0,72(sp)
   11cf0:	05010113          	addi	sp,sp,80
   11cf4:	00008067          	ret

0000000000011cf8 <read>:
   11cf8:	fc010113          	addi	sp,sp,-64
   11cfc:	02813c23          	sd	s0,56(sp)
   11d00:	04010413          	addi	s0,sp,64
   11d04:	00050793          	mv	a5,a0
   11d08:	fcb43823          	sd	a1,-48(s0)
   11d0c:	fcc43423          	sd	a2,-56(s0)
   11d10:	fcf42e23          	sw	a5,-36(s0)
   11d14:	fdc42e03          	lw	t3,-36(s0)
   11d18:	fd043e83          	ld	t4,-48(s0)
   11d1c:	fc843f03          	ld	t5,-56(s0)
   11d20:	fe843783          	ld	a5,-24(s0)
   11d24:	00078313          	mv	t1,a5
   11d28:	03f00893          	li	a7,63
   11d2c:	000e0513          	mv	a0,t3
   11d30:	000e8593          	mv	a1,t4
   11d34:	000f0613          	mv	a2,t5
   11d38:	00000073          	ecall
   11d3c:	00050313          	mv	t1,a0
   11d40:	fe643423          	sd	t1,-24(s0)
   11d44:	fe843783          	ld	a5,-24(s0)
   11d48:	0007879b          	sext.w	a5,a5
   11d4c:	00078513          	mv	a0,a5
   11d50:	03813403          	ld	s0,56(sp)
   11d54:	04010113          	addi	sp,sp,64
   11d58:	00008067          	ret

0000000000011d5c <sys_openat>:
   11d5c:	fd010113          	addi	sp,sp,-48
   11d60:	02813423          	sd	s0,40(sp)
   11d64:	03010413          	addi	s0,sp,48
   11d68:	00050793          	mv	a5,a0
   11d6c:	fcb43823          	sd	a1,-48(s0)
   11d70:	00060713          	mv	a4,a2
   11d74:	fcf42e23          	sw	a5,-36(s0)
   11d78:	00070793          	mv	a5,a4
   11d7c:	fcf42c23          	sw	a5,-40(s0)
   11d80:	fdc42e03          	lw	t3,-36(s0)
   11d84:	fd842f03          	lw	t5,-40(s0)
   11d88:	fd043e83          	ld	t4,-48(s0)
   11d8c:	fe843783          	ld	a5,-24(s0)
   11d90:	00078313          	mv	t1,a5
   11d94:	03800893          	li	a7,56
   11d98:	000e0513          	mv	a0,t3
   11d9c:	000e8593          	mv	a1,t4
   11da0:	000f0613          	mv	a2,t5
   11da4:	00000073          	ecall
   11da8:	00050313          	mv	t1,a0
   11dac:	fe643423          	sd	t1,-24(s0)
   11db0:	fe843783          	ld	a5,-24(s0)
   11db4:	0007879b          	sext.w	a5,a5
   11db8:	00078513          	mv	a0,a5
   11dbc:	02813403          	ld	s0,40(sp)
   11dc0:	03010113          	addi	sp,sp,48
   11dc4:	00008067          	ret

0000000000011dc8 <open>:
   11dc8:	fe010113          	addi	sp,sp,-32
   11dcc:	00113c23          	sd	ra,24(sp)
   11dd0:	00813823          	sd	s0,16(sp)
   11dd4:	02010413          	addi	s0,sp,32
   11dd8:	fea43423          	sd	a0,-24(s0)
   11ddc:	00058793          	mv	a5,a1
   11de0:	fef42223          	sw	a5,-28(s0)
   11de4:	fe442783          	lw	a5,-28(s0)
   11de8:	00078613          	mv	a2,a5
   11dec:	fe843583          	ld	a1,-24(s0)
   11df0:	f9c00513          	li	a0,-100
   11df4:	f69ff0ef          	jal	11d5c <sys_openat>
   11df8:	00050793          	mv	a5,a0
   11dfc:	00078513          	mv	a0,a5
   11e00:	01813083          	ld	ra,24(sp)
   11e04:	01013403          	ld	s0,16(sp)
   11e08:	02010113          	addi	sp,sp,32
   11e0c:	00008067          	ret

0000000000011e10 <close>:
   11e10:	fd010113          	addi	sp,sp,-48
   11e14:	02813423          	sd	s0,40(sp)
   11e18:	03010413          	addi	s0,sp,48
   11e1c:	00050793          	mv	a5,a0
   11e20:	fcf42e23          	sw	a5,-36(s0)
   11e24:	fdc42e03          	lw	t3,-36(s0)
   11e28:	fe843783          	ld	a5,-24(s0)
   11e2c:	00078313          	mv	t1,a5
   11e30:	03900893          	li	a7,57
   11e34:	000e0513          	mv	a0,t3
   11e38:	00000073          	ecall
   11e3c:	00050313          	mv	t1,a0
   11e40:	fe643423          	sd	t1,-24(s0)
   11e44:	fe843783          	ld	a5,-24(s0)
   11e48:	0007879b          	sext.w	a5,a5
   11e4c:	00078513          	mv	a0,a5
   11e50:	02813403          	ld	s0,40(sp)
   11e54:	03010113          	addi	sp,sp,48
   11e58:	00008067          	ret

0000000000011e5c <lseek>:
   11e5c:	fd010113          	addi	sp,sp,-48
   11e60:	02813423          	sd	s0,40(sp)
   11e64:	03010413          	addi	s0,sp,48
   11e68:	00050793          	mv	a5,a0
   11e6c:	00058693          	mv	a3,a1
   11e70:	00060713          	mv	a4,a2
   11e74:	fcf42e23          	sw	a5,-36(s0)
   11e78:	00068793          	mv	a5,a3
   11e7c:	fcf42c23          	sw	a5,-40(s0)
   11e80:	00070793          	mv	a5,a4
   11e84:	fcf42a23          	sw	a5,-44(s0)
   11e88:	fdc42e03          	lw	t3,-36(s0)
   11e8c:	fd842e83          	lw	t4,-40(s0)
   11e90:	fd442f03          	lw	t5,-44(s0)
   11e94:	fe843783          	ld	a5,-24(s0)
   11e98:	00078313          	mv	t1,a5
   11e9c:	03e00893          	li	a7,62
   11ea0:	000e0513          	mv	a0,t3
   11ea4:	000e8593          	mv	a1,t4
   11ea8:	000f0613          	mv	a2,t5
   11eac:	00000073          	ecall
   11eb0:	00050313          	mv	t1,a0
   11eb4:	fe643423          	sd	t1,-24(s0)
   11eb8:	fe843783          	ld	a5,-24(s0)
   11ebc:	0007879b          	sext.w	a5,a5
   11ec0:	00078513          	mv	a0,a5
   11ec4:	02813403          	ld	s0,40(sp)
   11ec8:	03010113          	addi	sp,sp,48
   11ecc:	00008067          	ret
