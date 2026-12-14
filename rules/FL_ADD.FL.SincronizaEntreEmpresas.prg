Local  nCount, cSQL, cFields, lRESULT, cSQL2, RadicalSub, cNomeEmpresa, cPrefixoMcCann
Declare cBDs[5]

** Inicializa array de bases de dados de destinos
cBDs[1]="PHCMcCann"
cBDs[2]="PHCAYE"
cBDs[3]="PHCExperientia"
cBDs[4]="PHCKiyomi"
cBDs[5]="PHCKyoho"
RadicalSub ="1"
lRESULT = .T.
NrCont = ""

cNomeEmpresa = Allt(Upper(m.ch_empresa))
cNomeEmpresa = Iif(cNomeEmpresa == "HORA", "MCCANN", cNomeEmpresa)
cPrefixoMcCann = Iif(cNomeEmpresa == "AYE", "MCE", "Hora")

If sfl.adding
	NrCont = fl.ncont
Else
	NrCont = Oldval('ncont','fl')
Endif


For nCount = 1 To Alen(cBDs)
	If At(cNomeEmpresa, Allt(Upper(cBDs[nCount]))) > 0
		Loop
	Endif
	Flag = 0
	cSQL = "SELECT * FROM " + cBDs(nCount) + ".dbo.fl WHERE ncont = '" + NrCont + "'"
	** Verifica se existe registo com a mesma referencia na base de dados de destino
	If u_sqlexec(cSQL, "crsFL")
		** Se não encontrou registos
		If Reccount("crsFL")=0
			If Pergunta("Pretende copiar este produto para a empresa " + cBDs[nCount] + "?")
				** Lista de campos a copiar
				cFields =  "flstamp, ncont, pncont, nome,u_codext, nome2,morada, local, codpost, pscm, pscmdesc, telefone,email,contacto, c1func, c1tele, c1fax, c1email, c2tacto,"
				cFields2 = cFields + "c2func,c2tele,c2fax,c2email, c3tacto, c3func, c3tele, c3fax, c3email,tpdesc"
				cFields3 = cFields2 + ",descregiva,moeda,nib,obs,ccusto,bic,iban,fref,conta,czonag,numcontrepres,tabiva,vencimento,pais,no,radicaltipoemp,operext,nocredit,sujirs"
				If fl.radicaltipoemp <> 1
					RadicalSub = Inputbox("Por favor digite o radical para a empresa: " + cBDs(nCount), "Radical Empresa")
				Endif

				** SQL INSERT de registo do produto na tabela e base de dados de destino
				cSQL = "INSERT INTO " + cBDs(nCount) + ".dbo.fl (" + cFields3 + ") VALUES ("
				** strings
				cSQL = cSQL + " '" + fl.flstamp + "'"
				cSQL = cSQL + ",'" + fl.ncont + "'"
				cSQL = cSQL + ",'" + fl.pncont + "'"
				cSQL = cSQL + ",'" + Strtran(fl.Nome,"'","''") + "'"
				cSQL = cSQL + ",'" + fl.u_codext + "'"
				cSQL = cSQL + ",'" + fl.nome2 + "'"
				cSQL = cSQL + ",'" + fl.morada + "'"
				cSQL = cSQL + ",'" + fl.Local + "'"
				cSQL = cSQL + ",'" + fl.codpost + "'"
				cSQL = cSQL + ",'" + Strtran(fl.pscm,"'","''") + "'"
				cSQL = cSQL + ",'" + Strtran(fl.pscmdesc,"'","''") + "'"
				cSQL = cSQL + ",'" + fl.telefone + "'"
				cSQL = cSQL + ",'" + fl.email + "'"
				cSQL = cSQL + ",'" + fl.contacto + "'"
				cSQL = cSQL + ",'" + fl.c1func + "'"
				cSQL = cSQL + ",'" + fl.c1tele + "'"
				cSQL = cSQL + ",'" + fl.c1fax + "'"
				cSQL = cSQL + ",'" + fl.c1email + "'"
				cSQL = cSQL + ",'" + fl.c2tacto + "'"
				cSQL = cSQL + ",'" + fl.c2func + "'"
				cSQL = cSQL + ",'" + fl.c2tele + "'"
				cSQL = cSQL + ",'" + fl.c2fax + "'"
				cSQL = cSQL + ",'" + fl.c2email + "'"
				cSQL = cSQL + ",'" + fl.c3tacto + "'"
				cSQL = cSQL + ",'" + fl.c3func + "'"
				cSQL = cSQL + ",'" + fl.c3tele + "'"
				cSQL = cSQL + ",'" + fl.c3fax + "'"
				cSQL = cSQL + ",'" + fl.c3email + "'"
				cSQL = cSQL + ",'" + fl.tpdesc + "'"
				cSQL = cSQL + ",'" + fl.descregiva + "'"
				cSQL = cSQL + ",'" + fl.moeda + "'"
				cSQL = cSQL + ",'" + fl.nib + "'"
				cSQL = cSQL + ",'" + Strtran(fl.obs,"'","''") + "'"
				cCustoCh =""
				If Allt(fl.ccusto) == ""
					cCustoCh =""
					cSQL = cSQL + ",''"
				Else
					cCustoCh = Substr(Allt(fl.ccusto),4,Len(Allt(fl.ccusto)))
					Do Case
						Case cBDs(nCount) = "PHCMcCann"
							cSQL = cSQL + ",'" + cPrefixoMcCann + cCustoCh + "'"
						Case   cBDs(nCount) = "PHCAYE"
							cSQL = cSQL + ",'AYE" + cCustoCh + "'"
						Case  cBDs(nCount) = "PHCExperientia"
							cSQL = cSQL + ",'EXP" + cCustoCh + "'"
						Case  cBDs(nCount) = "PHCKiyomi"
							cSQL = cSQL + ",'KIY" + cCustoCh + "'"
						Case  cBDs(nCount) = "PHCKyoho"
							cSQL = cSQL + ",'KYO" + cCustoCh + "'"
						Otherwise
							cSQL = cSQL + ",'" + Allt(fl.ccusto) + "'"
					Endcase
				Endif
				cSQL = cSQL + ",'" + fl.bic + "'"
				cSQL = cSQL + ",'" + fl.iban + "'"
				cSQL = cSQL + ",'" + fl.fref + "'"
				cSQL = cSQL + ",'" + fl.Conta + "'"
				cSQL = cSQL + ",'" + fl.czonag + "'"
				cSQL = cSQL + ",'" + fl.numcontrepres + "'"
				** numerics
				cSQL = cSQL + "," + Allt(Str(fl.tabiva,1)) + ""
				cSQL = cSQL + "," + Allt(Str(fl.vencimento,3)) + ""
				cSQL = cSQL + "," + Allt(Str(fl.pais,1)) + ""
				cSQL = cSQL + "," + Allt(Str(fl.no,10)) + ""
				cSQL = cSQL + "," + Allt(RadicalSub) + ""

				** logicals
				cSQL = cSQL + "," + Iif(fl.operext,"1","0") + ""
				cSQL = cSQL + "," + Iif(fl.nocredit,"1","0") + ""
				cSQL = cSQL + "," + Iif(fl.sujirs,"1","0") + ""
				cSQL = cSQL + ")"

				If u_sqlexec(cSQL, "crsFL2")
					** Foi enviado com sucesso.

					cSQL3 = "SELECT * FROM " + cBDs(nCount) + ".dbo.pc WHERE ncont = '" + fl.ncont + "' and ano =" + astr(m.mano) + " and recapit ='F'"
					u_sqlexec(cSQL3,"CrsContas")

					If Reccount("crscontas") = 0




						AnoToInsert = astr(m.mano)
						ActualAno = astr(Year(Date()))

						If ActualAno <> AnoToInsert
							AnoToInsert = Allt(Inputbox("Em que ano deseja criar a Conta de Fornecedor?","Introduzir ano para Conta de Fornecedor",astr(Year(Date()))))
						Endif

						If Allt(AnoToInsert) == ""
							AnoToInsert = astr(m.mano)
						Endif

						*** Cria Conta SNC
						cFieldsPC = "pcstamp,conta,descricao,ncont,recapit,integracao,ano,taxonomiasstamp,taxonomia,taxodescricao"
						cSQL2= ""
						cSQL2 = cSQL2 + "INSERT INTO " + cBDs(nCount) + ".dbo.pc (" + cFieldsPC + ") VALUES ("
						cSQL2 = cSQL2 + "'" + u_stamp() + "',"
						cSQL2 = cSQL2 + "'" + fl.Conta + "',"
						cSQL2 = cSQL2 + "'" + fl.Nome +"',"
						cSQL2 = cSQL2 + "'" + fl.ncont + "',"
						cSQL2 = cSQL2 + "'F',0," + AnoToInsert

						Do Case
							Case Left(fl.Conta,4) == "2211" && Cod 37
								cTaxonomia = ""
								cTaxonomia = cTaxonomia + "Select * from taxonomias where taxonomia =37"
								u_sqlexec(cTaxonomia,"CrsTax")
								cSQL2 = cSQL2 + ",'" + CrsTax.taxonomiasstamp + "',37,'" + CrsTax.descricao +"')"
							Case Left(fl.Conta,4) == "2212" && Cod 38
								cTaxonomia = ""
								cTaxonomia = cTaxonomia + "Select * from taxonomias where taxonomia =38"
								u_sqlexec(cTaxonomia,"CrsTax")
								cSQL2 = cSQL2 + ",'" + CrsTax.taxonomiasstamp + "',38,'" + CrsTax.descricao +"')"
							Case Left(fl.Conta,4) == "2213" && Cod 39
								cTaxonomia = ""
								cTaxonomia = cTaxonomia + "Select * from taxonomias where taxonomia =39"
								u_sqlexec(cTaxonomia,"CrsTax")
								cSQL2 = cSQL2 + ",'" + CrsTax.taxonomiasstamp + "',39,'" + CrsTax.descricao +"')"
							Case Left(fl.Conta,4) == "2214" && Cod 40
								cTaxonomia = ""
								cTaxonomia = cTaxonomia + "Select * from taxonomias where taxonomia =40"
								u_sqlexec(cTaxonomia,"CrsTax")
								cSQL2 = cSQL2 + ",'" + CrsTax.taxonomiasstamp + "',40,'" + CrsTax.descricao +"')"

							Case Left(fl.Conta,4) == "2215" && Cod 41
								cTaxonomia = ""
								cTaxonomia = cTaxonomia + "Select * from taxonomias where taxonomia =41"
								u_sqlexec(cTaxonomia,"CrsTax")
								cSQL2 = cSQL2 + ",'" + CrsTax.taxonomiasstamp + "',41,'" + CrsTax.descricao +"')"
							Case Left(fl.Conta,4) == "2216" && Cod 42
								cTaxonomia = ""
								cTaxonomia = cTaxonomia + "Select * from taxonomias where taxonomia =42"
								u_sqlexec(cTaxonomia,"CrsTax")
								cSQL2 = cSQL2 + ",'" + CrsTax.taxonomiasstamp + "',42,'" + CrsTax.descricao +"')"
							Otherwise && Cod 37
								cTaxonomia = ""
								cTaxonomia = cTaxonomia + "Select * from taxonomias where taxonomia =37"
								u_sqlexec(cTaxonomia,"CrsTax")
								cSQL2 = cSQL2 + ",'" + CrsTax.taxonomiasstamp + "',37,'" + CrsTax.descricao +"')"
						Endcase
						If u_sqlexec(cSQL2,"CrsInsertedPC")
							Messagebox("Criação de fornecedor efetuada na empresa " + cBDs[nCount] + ".", 0, "Informação")
						Else
							Messagebox("(2)Não foi possivel introduzir o fornecedor na empresa " + + cBDs[nCount] + ".", 0, "Alerta")
							Strtofile(cSQL2, "C:\Users\jcosta\Desktop\DEBUG.TXT")
							lRESULT = .F.
						Endif
					Endif
				Else
					Messagebox("(1)Não foi possivel introduzir o fornecedor na empresa " + + cBDs[nCount] + ".", 0, "Alerta")
					Strtofile(cSQL, "C:\temp\DEBUG.TXT")
					lRESULT = .F.
				Endif
			Endif

		Else
      If Pergunta("Pretende atualizar este produto para a empresa " + cBDs[nCount] + "?")
        *****VALIDA RADICAL
        If crsfl.radicaltipoemp <> fl.radicaltipoemp
          If Pergunta ("Foi encontrado um Radical diferente na empresa " +cBDs[nCount]+   ". Deseja alterar no destino?" )
            Flag = 1
            ContaLen = (Len(fl.Conta)-4)
            NovoRadical = ""
            NovoRadical =	Val(Inputbox("Por favor digite o radical para a empresa: " + cBDs(nCount), "Radical Empresa"))


            FlConta  = Left(fl.Conta,3) + astr(NovoRadical) + Right(fl.Conta,ContaLen)
            cSqlChange = "fl.radicaltipoemp = " + astr(NovoRadical) + ", fl.conta = '" + FlConta + "',"
          Endif
        Endif

        ** Foi encontrado registo equivalente
        **strings**
        cSQL2 = ""
        cSQL2 = cSQL2 + "UPDATE " + cBDs[nCount] + ".dbo.fl set "
        If Flag = 1
          cSQL2 = cSQL2 + cSqlChange
        Endif
        cSQL2 = cSQL2 + " fl.ncont='" + fl.ncont + "'"
        cSQL2 = cSQL2 + " ,fl.pncont='" + fl.pncont + "'"
        cSQL2 = cSQL2 + " ,fl.nome='" + fl.Nome + "'"
        *cSQL2 = cSQL2 + " ,fl.u_codext='" + fl.u_codext + "'"
        cSQL2 = cSQL2 + " ,fl.nome2='" + fl.nome2 + "'"
        cSQL2 = cSQL2 + " ,fl.morada='" + fl.morada + "'"
        cSQL2 = cSQL2 + " ,fl.local='" + fl.Local + "'"
        cSQL2 = cSQL2 + " ,fl.codpost='" + fl.codpost + "'"
        cSQL2 = cSQL2 + " ,fl.pscm='" + Strtran(fl.pscm,"'","''") + "'"
        cSQL2 = cSQL2 + " ,fl.pscmdesc='" + Strtran(fl.pscmdesc,"'","''") + "'"
        cSQL2 = cSQL2 + " ,fl.telefone='" + fl.telefone + "'"
        cSQL2 = cSQL2 + " ,fl.contacto='" + fl.contacto + "'"
        cSQL2 = cSQL2 + " ,fl.c1func='" + fl.c1func + "'"
        cSQL2 = cSQL2 + " ,fl.c1tele='" + fl.c1tele + "'"
        cSQL2 = cSQL2 + " ,fl.c1fax='" + fl.c1fax + "'"
        cSQL2 = cSQL2 + " ,fl.c1email='" + fl.c1email + "'"
        cSQL2 = cSQL2 + " ,fl.c2tacto='" + fl.c2tacto + "'"
        cSQL2 = cSQL2 + " ,fl.c2func='" + fl.c2func + "'"
        cSQL2 = cSQL2 + " ,fl.c2tele='" + fl.c2tele + "'"
        cSQL2 = cSQL2 + " ,fl.c2fax='" + fl.c2fax + "'"
        cSQL2 = cSQL2 + " ,fl.c2email='" + fl.c2email + "'"
        cSQL2 = cSQL2 + " ,fl.c3tacto='" + fl.c3tacto + "'"
        cSQL2 = cSQL2 + " ,fl.c3func='" + fl.c3func + "'"
        cSQL2 = cSQL2 + " ,fl.c3tele='" + fl.c3tele + "'"
        cSQL2 = cSQL2 + " ,fl.c3fax='" + fl.c3fax + "'"
        cSQL2 = cSQL2 + " ,fl.c3email='" + fl.c3email + "'"
        cSQL2 = cSQL2 + " ,fl.tpdesc='" + fl.tpdesc + "'"
        cSQL2 = cSQL2 + " ,fl.descregiva='" + fl.descregiva + "'"
        cSQL2 = cSQL2 + " ,fl.ousrinis='" + fl.ousrinis + "'"
        cSQL2 = cSQL2 + " ,fl.usrinis='" + fl.usrinis + "'"
        cSQL2 = cSQL2 + " ,fl.moeda='" + fl.moeda + "'"
        cSQL2 = cSQL2 + " ,fl.obs='" + fl.obs + "'"
        cCustoCh =""
        If Allt(fl.ccusto) == ""
          cCustoCh =""
          cSQL2 = cSQL2 + " ,fl.ccusto=''"
        Else

          cCustoCh = Substr(Allt(fl.ccusto),4,Len(Allt(fl.ccusto)))
          Do Case
            Case cBDs(nCount) = "PHCMcCann"
              cSQL2 = cSQL2 + " ,fl.ccusto='" + cPrefixoMcCann + cCustoCh + "'"
            Case   cBDs(nCount) = "PHCAYE"
              cSQL2 = cSQL2 + " ,fl.ccusto='AYE" + cCustoCh + "'"
            Case  cBDs(nCount) = "PHCExperientia"
              cSQL2 = cSQL2 + " ,fl.ccusto='EXP" + cCustoCh + "'"
            Case  cBDs(nCount) = "PHCKiyomi"
              cSQL2 = cSQL2 + " ,fl.ccusto='KIY" + cCustoCh + "'"
            Case  cBDs(nCount) = "PHCKyoho"
              cSQL2 = cSQL2 + " ,fl.ccusto='KYO" + cCustoCh + "'"
            Otherwise
              cSQL2 = cSQL2 + " ,fl.ccusto='" + cCustoCh + "'"
          Endcase
        Endif

        cSQL2 = cSQL2 + " ,fl.bic='" + fl.bic + "'"
        cSQL2 = cSQL2 + " ,fl.iban='" + fl.iban + "'"
        cSQL2 = cSQL2 + " ,fl.fref='" + fl.fref + "'"
        cSQL2 = cSQL2 + " ,fl.czonag='" + fl.czonag + "'"
        cSQL2 = cSQL2 + " ,fl.numcontrepres='" + fl.numcontrepres + "'"

        **numericos**
        cSQL2 = cSQL2 + " ,fl.tabiva =" + Allt(Str(fl.tabiva,1))
        cSQL2 = cSQL2 + " ,fl.vencimento =" + Allt(Str(fl.vencimento,3))
        cSQL2 = cSQL2 + " ,fl.pais =" + Allt(Str(fl.pais,1))
        cSQL2 = cSQL2 + " ,fl.no =" + Allt(Str(fl.no,10))
        **logicos**
        cSQL2 = cSQL2 + ",fl.operext=" + Iif(fl.operext,"1","0")
        cSQL2 = cSQL2 + ",fl.nocredit=" + Iif(fl.nocredit,"1","0")
        cSQL2 = cSQL2 + ",fl.sujirs=" + Iif(fl.sujirs,"1","0")
        cSQL2 = cSQL2 + ",fl.inactivo=" + Iif(fl.inactivo,"1","0")
        cSQL2 = cSQL2 + " WHERE ncont='" + NrCont + "'"

        z = ""
        If sfl.adding
          z = fl.Conta
        Else
          z = Oldval("fl.conta")
        Endif

        If u_sqlexec(cSQL2, "CrsFL_UPDATE")
          cSQL9 = "UPDATE " + cBDs(nCount) + ".dbo.pc"
          cSQL9 = cSQL9 + " set  conta ='" + Allt(fl.Conta) + "', ncont = '" + fl.ncont + "',descricao = '" + fl.Nome + "'"
          cSQL9 = cSQL9 + " Where conta = '" + z + "' and ano =" + astr(m.mano)

          If u_sqlexec(cSQL9)
            Messagebox("Fornecedor atualizado com sucesso na empresa " + cBDs[nCount] + "!",0,"Informação")
          Else
            Messagebox("(2)Ocorreu um erro.")
          Endif

        Else
          Messagebox("Erro na atualização do fornecedor na empresa " + cBDs[nCount] + "!",0,"Erro")
          *Strtofile(cSQL2, "C:\Users\jcosta\Desktop\ERRO_UPDATE.TXT")
          lRESULT = .F.
        Endif
      Endif
		Endif
	Else
		*Messagebox(cSQL)
	Endif
	** fecha cursores
	If Used("crsFL")
		fecha("crsFL")
	Endif
	If Used("crsFL2")
		fecha("crsFL2")
	Endif

	If Used("CrsFL_UPDATE")
		fecha("CrsFL_UPDATE")
	Endif

Endfor

Return lRESULT