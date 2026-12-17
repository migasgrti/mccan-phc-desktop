*!* Experientia
Local ImportFile, DocLock, lModoValidacao, ValidaDeb, ValidaCred, ValidaDoc,ValidaNcont

ValidaDoc = ""
ValidaNcont=""
RecapIns=""
ValidaDeb= 0
ValidaCred= 0
StrOrcamento =""
StrOrdemCompra =""
cFieldListCc =""
valorbasereg=0
valorivareg= 0
ValIrs = 0
FlagedIRS = 0
If sdo.adding Or sdo.editing
	Return
Endif


ImportFile= Getfile("*","Nome do Ficheiro","Escolher",1,"Escolha o ficheiro")								&&GetFile
If Empty(ImportFile)
	Return
Endif
cFicheiro = Allt(Justfname(ImportFile))

cPath = Allt(Substr(ImportFile, 1, Rat("\", ImportFile)-1))
cFile = Strtran(Allt(Substr(ImportFile, Rat("\", ImportFile)+1))," ","_")

cDest =  '"' + cPath + "\IMPORTADOS\" + cFile + '"'
ImportFile2 = '"' + ImportFile + '"'
ImportFile3 = ImportFile2 + " " + cDest





cSqlFile = "SELECT * FROM do WHERE u_ficheiro like '" + cFicheiro + "'"												&&Valida existencia do ficheiro
If u_sqlexec(cSqlFile, "CrsFile")
	If Reccount("CrsFIle")>0
		Messagebox("Ficheiro (" + cFicheiro + ") já foi importado. Confirme p.f.", 0, "Alerta")
		Return .F.
	Endif
Endif

If Left(Upper(cFicheiro),1) == "V" 																						&& Checka se é Fornecedor ou Cliente
	FlagInsert = "CC"
	FlagInsert2 = "CL"
	cFieldListCc = "ccstamp,nrdoc,"
Else
	If Left(Upper(cFicheiro),1) == "C"
		FlagInsert = "FC"
		FlagInsert2 ="FL"
		cFieldListCc = "fcstamp,adoc,"
	Else
		Messagebox("Ficheiro (" + cFicheiro + ") inválido para importação. Confirme p.f.", 0, "Alerta")
		Return .F.
	Endif
Endif
cFieldListCc = cFieldListCc  + "datalc,dataven,cm,cmdesc,origem,intid,moeda,no,nome,edeb,deb,ecred,cred,tipo,zona,pais,obs,obscob,situacao,fref,ccusto"
cFieldListCc = cFieldListCc  + ",operext,u_orcam,u_ordemc,u_snc,u_matchpay,u_arquivo,u_dataemis,ousrinis,usrinis,ousrhora,usrhora"
If Pergunta("Pretende importação do ficheiro (" + cFicheiro + ") em modo de validação [executa todas as validações ao conteúdo mas não importa para o PHC]?")
	lModoValidacao = .T.
Endif

If Used ("adlog")
	fecha("adlog")
Endif

Create Cursor ADLOG(Empresa c(3), Ncont c(10), Tipodoc c(2),Adoc c(20), Moeda c(4), Orcamento c(60), OrdemC c(60), Cred c(20), Deb c(20), cCusto c(20), Prazopg c(10), Data c(10), Dataven c(10), Dino c(2), NlancaAdlog c(10), Conta c(15), DescriMov c(60), cLucro c(20), codProd c(20), campanha c(20), IrsFromFile c(20))

Select ADLOG
Append From (ImportFile) Type Sdf
Go Top In ADLOG

ValidaDoc = Allt(Strtran(ADLOG.Adoc,"'","''"))
ValidaNcont = Allt(ADLOG.Ncont)
Scan

	Replace Empresa With Allt(ADLOG.Empresa) In "adlog"
	Replace Ncont With Allt(ADLOG.Ncont) In "adlog"
	Replace Tipodoc With Allt(ADLOG.Tipodoc) In "adlog"
	Replace Adoc With Allt(Strtran(ADLOG.Adoc,"'","''")) In "adlog"
	Replace Moeda With Allt(ADLOG.Moeda) In "adlog"
	Replace Orcamento With Allt(ADLOG.Orcamento) In "adlog"
	Replace OrdemC With Allt(ADLOG.OrdemC) In "adlog"
	Replace Cred With Allt(ADLOG.Cred) In "adlog"
	Replace Deb With Allt(ADLOG.Deb) In "adlog"
	Replace cCusto With Allt(ADLOG.cCusto) In "adlog"
	Replace Prazopg With Allt(ADLOG.Prazopg) In "adlog"
	Replace Data With Substr(Allt(ADLOG.Data),7,4) + "-" + Substr(Allt(ADLOG.Data),4,2) + "-" + Substr(Allt(ADLOG.Data),1,2) In "adlog"
	Replace Dataven With Substr(Allt(ADLOG.Dataven),7,4) + "-" + Substr(Allt(ADLOG.Dataven),4,2) + "-" +Substr(Allt(ADLOG.Dataven),1,2) In "adlog"
	Replace Dino With Allt(ADLOG.Dino) In "adlog"
	Replace NlancaAdlog With Allt(ADLOG.NlancaAdlog) In "adlog"
	Replace Conta With Allt(ADLOG.Conta) In "adlog"
	Replace DescriMov With Allt(Strtran(ADLOG.DescriMov,"'","")) In "adlog"
	Replace Deb With Allt(Strtran(ADLOG.Deb,".",",")) In "adlog"
	Replace Cred With Allt(Strtran(ADLOG.Cred,".",",")) In "adlog"
	Replace cLucro With Allt(ADLOG.cLucro) In "adlog"
	Replace codProd With Allt(ADLOG.codProd) In "adlog"
	Replace campanha With Allt(ADLOG.campanha) In "adlog"
	Replace IrsFromFile With Allt(Strtran(ADLOG.IrsFromFile,".",",")) In "adlog"

	If ValidaDoc == Allt(ADLOG.Adoc) And ValidaNcont == Allt(ADLOG.Ncont)

		ValidaDeb = ValidaDeb + Val(ADLOG.Deb)														&& Valida DEBs/CREDs
		ValidaCred = ValidaCred + Val(ADLOG.Cred)
		If Recno("adlog") = Reccount("adlog")

			If Round(ValidaDeb,2) == Round(ValidaCred,2)
			Else
				Messagebox("O Documento (" + Allt(ValidaDoc) + ") encontra-se desbalanceado DEB:" +  astr(ValidaDeb)  +" | CRED:" + astr(ValidaCred) + " .(1) Confirme p.f.", 0, "Alerta")
				If Pergunta("Pretende visualizar os movimentos?")
					mostrameisto("adlog")
				Endif
				Return .F.
			Endif


		Endif
	Else

		If Round(ValidaDeb,2) <>  Round(ValidaCred,2)
			Messagebox("O Documento (" + Allt(ValidaDoc) + ") encontra-se desbalanceado DEB:" +  astr(ValidaDeb)  +" | CRED:" + astr(ValidaCred) + " .(2) Confirme p.f.", 0, "Alerta")
			If Pergunta("Pretende visualizar os movimentos?")
				mostrameisto("adlog")
			Endif
			Return .F.
		Endif
		ValidaDoc = Allt(ADLOG.Adoc)
		ValidaNcont = Allt(ADLOG.Ncont)
		ValidaDeb = 0 + Val(ADLOG.Deb)
		ValidaCred = 0 + Val(ADLOG.Cred)
	Endif

	***********************
	Do Case																								&& Valida Empresa
		Case Allt(Upper(ADLOG.Empresa)) == "MCE" And Allt(Upper(m.ch_empresa)) == "MCCANN"
		Case Allt(Upper(ADLOG.Empresa)) == "AYE" And Allt(Upper(m.ch_empresa)) == "AYE"
		Case Allt(Upper(ADLOG.Empresa)) == "EXP" And Allt(Upper(m.ch_empresa)) == "EXPERIENTIA"
		Case Allt(Upper(ADLOG.Empresa)) == "KIY" And Allt(Upper(m.ch_empresa)) == "KIYOMI"
		Case Allt(Upper(ADLOG.Empresa)) == "KYO" And Allt(Upper(m.ch_empresa)) == "KYOHO"
		Otherwise
			Messagebox("Ficheiro (" + cFicheiro + ") não pertence a esta empresa. Confirme p.f.", 0, "Alerta")
			Return .F.
	Endcase
	********************
	If Used ("crsCL")																					&& Valida Existencia do Cliente/Fornecedor
		fecha("crsCl")
	Endif
	If Empty(Allt(ADLOG.Ncont))
		Messagebox("Linha Nº (" + astr(Recno("adlog")) + ") do ficheiro contem Nº contribuinte vazio. Confirme p.f.", 0, "Alerta")
		Return .F.
	Endif
	cSqlCL=""
	cSqlCL = cSqlCL + "Select * from "+ FlagInsert2 + " where no = " + Allt(ADLOG.Ncont) + " and inactivo=0"
	If u_sqlexec(cSqlCL,"CrsCL")
		If Reccount("crscl") < 1
			If Pergunta("Erro na pesquisa do cliente/fornecedor com contribuinte (" + Allt(ADLOG.Ncont) + ") .Pertende ver a pesquisa? ", 0, "Alerta")
				mostrameisto("crsCL")
			Endif
			Return .F.
		Endif
	Else
		Messagebox("Erro na Pesquisa do Cliente")
	Endif
	********************
	If Used ("crsDC")																					&& Valida Existencia do Documento Contabilistico
		fecha("crsDC")
	Endif
	cSqlDC = ""
	cSqlDC = cSqlDC + "Select * from dc where docno = " + Allt(ADLOG.Tipodoc)
	If u_sqlexec(cSqlDC,"CrsDC")
		If Reccount("crsDC") <> 1
			If Pergunta("Erro na pesquisa do documento Nº (" + Allt(ADLOG.Tipodoc) + ") .Pertende ver a pesquisa? ", 0, "Alerta")
				mostrameisto("crsDC")
			Endif
			Return .F.
		Endif
	Else
		Messagebox("Erro na Pesquisa do Documento Contabilistico")
	Endif
	****************
	If Used ("crsDO")																					&& Valida Existencia do Documento no Sistema
		fecha("crsDO")
	Endif
	cSqlDO = ""
	cSqlDO = cSqlDO + "Select * from do where dino = "+ Allt(ADLOG.Dino) + " and  adoc = '" + Allt(ADLOG.Adoc) + "' and ncont like '" + Allt(ADLOG.Ncont) + "' and year(data) = " + Left(Allt(ADLOG.Dataven),4)

	If u_sqlexec(cSqlDO,"CrsDO")
		If Reccount("crsDO") <> 0
			If Pergunta("Encontrado documento Nº (" + Allt(ADLOG.Adoc) + ") já existente no sistema .Pertende ver a pesquisa? ", 0, "Alerta")
				mostrameisto("crsDO")
			Endif
			Return .F.
		Endif
	Else
		Messagebox("Erro na Pesquisa do Doc")
	Endif
	*****************
	If Used ("CrsDI")																					&& Valida Nº do Diário
		fecha("CrsDI")
	Endif
	cSqlDI = ""
	cSqlDI = cSqlDI + "select max(isnull(dilno,0))+1 as dilno,dinome as descricao from do where  dino = " + Allt(ADLOG.Dino) + " and ano = " + Left(Allt(ADLOG.Dataven),4) + " group by do.dinome"
	If u_sqlexec(cSqlDI,"CrsDI")
		If Reccount("crsDI") <> 1
			fecha("crsDI")
			cgetDiario = "select 1 as dilno , descricao from di where diano ="+ Left(Allt(ADLOG.Dataven),4) + " and dino=" + Allt(ADLOG.Dino)
			u_sqlexec(cgetDiario,"crsDI")
			If Reccount("crsDI") <> 1
				If Pergunta("Erro na pesquisa do Diário Nº (" + Allt(ADLOG.Dino) + ").Pertende ver a pesquisa? ", 0, "Alerta")
					mostrameisto("crsDI")
				Endif
				Return .F.
			Endif
		Endif
	Else
		Messagebox("Erro na Pesquisa do Diário")
	Endif
	***************
	If Used ("CrsCU")																					&& Valida Centro de Custo
		fecha("CrsCU")
	Endif
	cSqlCU = ""
	cSqlCU = cSqlCU + "Select * from cu where cct ='" + Allt(ADLOG.cCusto) + "'"
	If u_sqlexec(cSqlCU,"CrsCU")
		If Reccount("crsCU") <> 1
			Messagebox("O centro de custo (" + Allt(ADLOG.cCusto) + ") não pertence a  empresa. Confirme p.f.", 0, "Alerta")
			Return .F.
		Endif
	Else
		Messagebox("Erro na Pesquisa do Centro de Custo")
	Endif
	***************
	If Used ("CrsPC")																					&& Valida Conta no Plano de Contas / Ano
		fecha("CrsPC")
	Endif
	cSqlPC = ""
	cSqlPC = cSqlPC + "Select * from pc where integracao=0 and conta ='" + Allt(ADLOG.Conta) + "' and ano = " +  Left(Allt(ADLOG.Dataven),4)
	If u_sqlexec(cSqlPC,"CrsPC")
		If Reccount("crsPC") <> 1
			Messagebox("A conta (" + Allt(ADLOG.Conta) + ") não foi encontrada ou é de integração. Confirme p.f.", 0, "Alerta")
			Return .F.
		Endif
	Else
		Messagebox("Erro na Pesquisa da Conta")
	Endif



	If Used ("crsparam")

		fecha("crsparam")
	Endif

	cSqlParam = ""
	cSqlParam = cSqlParam + "Select * from para1 where descricao = 'mc_dataf' "

	u_sqlexec(cSqlParam,"crsparam")

	Datavalida2 = Substr(ADLOG.Dataven,9,2) + "." + Substr(ADLOG.Dataven,6,2)  + "." + Substr(ADLOG.Dataven,1,4)
	If Ctod(Datavalida2) <= Ctod(crsparam.valor)
		If Allt(m.m_chinis) <> "SA"
			Messagebox("O documento (" + Allt(ADLOG.Adoc) + ") contem data de periodo contabilistico já fechado (" + Datavalida2  +  "). Confirme p.f.",0,"Alerta")
			Return
		Endif
	Endif
Endscan

mostrameisto("adlog")

If lModoValidacao = .T.
	If Pergunta("Pretende continuar com a importação dos documentos?")
		** continua
	Else
		Messagebox("Terminado!",0,"Informação")
		Return .T.
	Endif

Endif

Go Top In ADLOG

ValidaDoc = ADLOG.Adoc
ValidaNcont = ADLOG.Ncont
cMatchPay = 0
InsertStamp = u_stamp()
lOrdem = 0
cTime = Ttoc(Datetime(), 2)
cUser = m.m_chinis
Flaged = 0
Ordem = 0
cVarxb = 0
Prazopg2=""
InsertCC = 0
NrMPDocs = 0
CheckMPDocs = .T.
NrDocsValidosMP = 0

If Used("CrsAgrupaML")
  fecha("CrsAgrupaML")
Endif
If Used("CrsMapaML")
  fecha("CrsMapaML")
Endif
Create Cursor CrsAgrupaML (Adoc c(20), Ncont c(10), Conta c(15), cCusto c(20), ;
  cLucro c(20), codProd c(20), campanha c(20), Tipodoc c(2), Dino c(2), ;
  Moeda c(4), Data c(10), Dataven c(10), Prazopg c(10), lDeb l, lCred l, ;
  nPrimeiro i, nDeb n(18,4), nCred n(18,4), nDebEsc n(18,2), ;
  nCredEsc n(18,2), Orcamento m, OrdemC m, Pares m)
Create Cursor CrsMapaML (nRec i, nGrupo i)
Index On nRec Tag nRec

Select ADLOG
Go Top In "adlog"
Scan
  If Inlist(Left(Allt(ADLOG.Conta),3),"211","221","238")
    nRecAgrupa = Recno("adlog")
    cDocAgrupa = Allt(ADLOG.Adoc)
    cNcontAgrupa = Allt(ADLOG.Ncont)
    cContaAgrupa = Allt(ADLOG.Conta)
    cCustoAgrupa = Allt(ADLOG.cCusto)
    cLucroAgrupa = Allt(ADLOG.cLucro)
    cCodProdAgrupa = Allt(ADLOG.codProd)
    cCampanhaAgrupa = Allt(ADLOG.campanha)
    cTipoDocAgrupa = Allt(ADLOG.Tipodoc)
    cDinoAgrupa = Allt(ADLOG.Dino)
    cMoedaAgrupa = Allt(ADLOG.Moeda)
    cDataAgrupa = Allt(ADLOG.Data)
    cDatavenAgrupa = Allt(ADLOG.Dataven)
    cPrazoAgrupa = Allt(ADLOG.Prazopg)
    lDebAgrupa = Val(ADLOG.Deb) <> 0
    lCredAgrupa = Val(ADLOG.Cred) <> 0
    nDebAgrupa = Val(ADLOG.Deb)
    nCredAgrupa = Val(ADLOG.Cred)
    cOrcamAgrupa = Allt(ADLOG.Orcamento)
    cOrdemAgrupa = Allt(ADLOG.OrdemC)

    Select CrsAgrupaML
    Locate For Allt(CrsAgrupaML.Adoc) == cDocAgrupa And ;
      Allt(CrsAgrupaML.Ncont) == cNcontAgrupa And ;
      Allt(CrsAgrupaML.Conta) == cContaAgrupa And ;
      Allt(CrsAgrupaML.cCusto) == cCustoAgrupa And ;
      Allt(CrsAgrupaML.cLucro) == cLucroAgrupa And ;
      Allt(CrsAgrupaML.codProd) == cCodProdAgrupa And ;
      Allt(CrsAgrupaML.campanha) == cCampanhaAgrupa And ;
      Allt(CrsAgrupaML.Tipodoc) == cTipoDocAgrupa And ;
      Allt(CrsAgrupaML.Dino) == cDinoAgrupa And ;
      Allt(CrsAgrupaML.Moeda) == cMoedaAgrupa And ;
      Allt(CrsAgrupaML.Data) == cDataAgrupa And ;
      Allt(CrsAgrupaML.Dataven) == cDatavenAgrupa And ;
      Allt(CrsAgrupaML.Prazopg) == cPrazoAgrupa And ;
      CrsAgrupaML.lDeb == lDebAgrupa And CrsAgrupaML.lCred == lCredAgrupa

    If !Found("CrsAgrupaML")
      Append Blank In "CrsAgrupaML"
      Replace Adoc With cDocAgrupa, Ncont With cNcontAgrupa, ;
        Conta With cContaAgrupa, cCusto With cCustoAgrupa, ;
        cLucro With cLucroAgrupa, codProd With cCodProdAgrupa, ;
        campanha With cCampanhaAgrupa, Tipodoc With cTipoDocAgrupa, ;
        Dino With cDinoAgrupa, Moeda With cMoedaAgrupa, ;
        Data With cDataAgrupa, Dataven With cDatavenAgrupa, ;
        Prazopg With cPrazoAgrupa, lDeb With lDebAgrupa, ;
        lCred With lCredAgrupa, nPrimeiro With nRecAgrupa In "CrsAgrupaML"
    Endif

    Replace nDeb With CrsAgrupaML.nDeb + nDebAgrupa, ;
      nCred With CrsAgrupaML.nCred + nCredAgrupa, ;
      nDebEsc With CrsAgrupaML.nDebEsc + Round(nDebAgrupa*200.482,2), ;
      nCredEsc With CrsAgrupaML.nCredEsc + Round(nCredAgrupa*200.482,2) ;
      In "CrsAgrupaML"

    If !Empty(cOrcamAgrupa) And ;
      Atc(";" + cOrcamAgrupa + ";",";" + CrsAgrupaML.Orcamento + ";") = 0
      Replace Orcamento With CrsAgrupaML.Orcamento + ;
        Iif(Empty(CrsAgrupaML.Orcamento),"",";") + cOrcamAgrupa In "CrsAgrupaML"
    Endif
    If !Empty(cOrdemAgrupa) And ;
      Atc(";" + cOrdemAgrupa + ";",";" + CrsAgrupaML.OrdemC + ";") = 0
      Replace OrdemC With CrsAgrupaML.OrdemC + ;
        Iif(Empty(CrsAgrupaML.OrdemC),"",";") + cOrdemAgrupa In "CrsAgrupaML"
    Endif
    If !Empty(cOrcamAgrupa) And !Empty(cOrdemAgrupa)
      cParAgrupa = cOrcamAgrupa + "|" + cOrdemAgrupa
      If Atc(";" + cParAgrupa + ";",";" + CrsAgrupaML.Pares + ";") = 0
        Replace Pares With CrsAgrupaML.Pares + ;
          Iif(Empty(CrsAgrupaML.Pares),"",";") + cParAgrupa In "CrsAgrupaML"
      Endif
    Endif
    nGrupoAgrupa = Recno("CrsAgrupaML")
    Select CrsMapaML
    Append Blank In "CrsMapaML"
    Replace nRec With nRecAgrupa, nGrupo With nGrupoAgrupa In "CrsMapaML"
    Select ADLOG
  Endif
Endscan

If Used("CrsContasSNC")
  fecha("CrsContasSNC")
Endif
If Used("CrsMultiplasSNC")
  fecha("CrsMultiplasSNC")
Endif
Select Adoc, Ncont, Conta From CrsAgrupaML ;
  Group By Adoc, Ncont, Conta Into Cursor CrsContasSNC
Select Adoc, Ncont, Count(*) As nContas From CrsContasSNC ;
  Group By Adoc, Ncont Having Count(*) > 1 Into Cursor CrsMultiplasSNC
If Reccount("CrsMultiplasSNC") > 0
  Go Top In "CrsMultiplasSNC"
  Messagebox("O documento (" + Allt(CrsMultiplasSNC.Adoc) + ;
    ") possui movimentos de conta corrente em mais do que uma conta SNC.",16,"Alerta")
  Return .F.
Endif

Select ADLOG
Go Top In "adlog"
Do While !Eof("adlog")


	If InsertCC > 0
		ValidaDoc = ADLOG.Adoc
		ValidaNcont = ADLOG.Ncont
    Prazopg2 = ""
		InsertCC = 0
	Endif
	*Messagebox("VALIDADOC =" + ValidaDoc + " DOCATUAL: " + ADLOG.Adoc + " RECNO: " + astr(Recno("ADLOG")) + " RECCOUNT: " + astr(Reccount("ADLOG")) )

	If ValidaDoc == ADLOG.Adoc And ValidaNcont == ADLOG.Ncont																					&& INSERT ML


		If FlagInsert == "FC" And !Empty(Allt(ADLOG.Orcamento)) And !Empty(Allt(ADLOG.OrdemC))

			RecAtualMP = Recno("adlog")
			If CheckMPDocs
				Do While !Eof("adlog")																											&&VALIDA NR LINHAS PARA MP
					If ValidaDoc == ADLOG.Adoc And ValidaNcont == ADLOG.Ncont And !Empty(Allt(ADLOG.Orcamento)) And !Empty(Allt(ADLOG.OrdemC))
						NrMPDocs = NrMPDocs +1
					Endif
					Skip In "adlog"
				Enddo
				CheckMPDocs = .F.
			Endif


			Goto RecAtualMP In "Adlog"       				&&VOLTA AO DOC EM QUE ESTAVA


			cSqlMatch = ""
			cParMatch = Allt(Strtran(ADLOG.Orcamento,"'","''")) + "|" + Allt(Strtran(ADLOG.OrdemC,"'","''"))
			cSqlMatch = cSqlMatch + "Select * from ml where dino=1 and (charindex(';" + cParMatch + ";',';' + isnull(u_desc1,'') + ';') > 0"
			cSqlMatch = cSqlMatch + " or (isnull(u_desc1,'') = '' and u_orcam = '" + Allt(Strtran(ADLOG.Orcamento,"'","''")) + "' and u_ordemc = '" + Allt(Strtran(ADLOG.OrdemC,"'","''")) + "')"
			cSqlMatch = cSqlMatch + " or (isnull(u_desc1,'') = '' and u_orcam = '" + Allt(Strtran(ADLOG.Orcamento,"'","''")) + "' and descritivo like '%" + Allt(Strtran(ADLOG.OrdemC,"'","''")) + "%')) and dostamp in (select ccstamp from rl)"
			If u_sqlexec(cSqlMatch, "crsMatch")
				If Reccount("crsMatch")>0
					cSqlMatch2 =""
					cSqlMatch2 = cSqlMatch2 + "Select  sum(edeb-edebf) as Debf,sum(ecred-ecredf) as Credf from cc where ccstamp ='" + crsmatch.dostamp + "'"
					u_sqlexec(cSqlMatch2,"CrsMatch2")

					If crsmatch2.debf = 0 And crsmatch2.credf = 0
						NrDocsValidosMP =  NrDocsValidosMP +1
						If cVarxb = 0 And  (NrDocsValidosMP = NrMPDocs )
							cVarxb = 1
							*Messagebox("Para o documento " + ADLOG.Adoc + " Orçamento " + Allt(ADLOG.Orcamento) + " e Ordem de Compra " + Allt(ADLOG.OrdemC)+ ".",0,"MatchPay encontrado", 3000)

						Endif
					Endif
				Else
					**Messagebox(cSQLx,0,"MatchPay não encontrado")
				Endif
			Else
				Messagebox("Impossivel obter informação acerca de documentos de conta corrente para verificação de MATCH PAYMENT.",0,"Aviso")
			Endif																																				&&Fim Matchpay
		Endif











    * O prazo pode vir preenchido numa unica linha do documento.
    If !Empty(ADLOG.Prazopg)
      Prazopg2 = Right(Allt(ADLOG.Prazopg),3)
      If !Isdigit(Left(Prazopg2,1))
        Prazopg2 = Right(Prazopg2,2)
      Endif
    Endif
		lOrdem = lOrdem + 1000
		Ordem = Ordem + (lOrdem*10)

		If Used ("CrsDI")																																&& DADOS DIÁRIO
			fecha("CrsDI")
		Endif
		cSqlDI = ""
		cSqlDI = cSqlDI + "select max(isnull(dilno,0))+1 as dilno,dinome as descricao from do where  dino = " + Allt(ADLOG.Dino) + " and ano = " + Left(Allt(ADLOG.Dataven),4) + " group by do.dinome"
		If u_sqlexec(cSqlDI,"CrsDI")
			If Reccount("crsDI") <> 1
				fecha("crsDI")
				cgetDiario = "select 1 as dilno , descricao from di where diano ="+ Left(Allt(ADLOG.Dataven),4) + " and dino=" + Allt(ADLOG.Dino)
				u_sqlexec(cgetDiario,"crsDI")
				If Reccount("crsDI") <> 1
					If Pergunta("Erro na pesquisa do Diário Nº (" + Allt(ADLOG.Dino) + ").Pertende ver a pesquisa? ", 0, "Alerta")
						mostrameisto("crsDI")
					Endif
					Return .F.
				Endif
			Endif
		Else
			Messagebox("Erro na Pesquisa do Diário")
		Endif
		If Used ("crsDC")																													&& DADOS DOCUMENTO CONTABILISTICO
			fecha("crsDC")
		Endif
		cSqlDC = ""
		cSqlDC = cSqlDC + "Select * from dc where docno = " + Allt(ADLOG.Tipodoc)
		If u_sqlexec(cSqlDC,"CrsDC")
			If Reccount("crsDC") <> 1
				If Pergunta("Erro na pesquisa do documento Nº (" + Allt(ADLOG.Tipodoc) + ") .Pertende ver a pesquisa? ", 0, "Alerta")
					mostrameisto("crsDC")
				Endif
				Return .F.
			Endif
		Else
			Messagebox("Erro na Pesquisa do Documento Contabilistico")
		Endif
		If Used ("CrsPC")																					&& DADOS CONTA
			fecha("CrsPC")
		Endif
		cSqlPC = ""
		cSqlPC = cSqlPC + "Select * from pc where conta ='" + Allt(ADLOG.Conta) + "' and ano = " +  Left(Allt(ADLOG.Dataven),4)
		If u_sqlexec(cSqlPC,"CrsPC")
			If Reccount("crsPC") <> 1
				Messagebox("A conta (" + Allt(ADLOG.Conta) + ") não foi encontrada. Confirme p.f.", 0, "Alerta")
				Return .F.
			Endif
		Else
			Messagebox("Erro na Pesquisa da Conta")
		Endif


		If Used ("crsCL")																					&& Valida Existencia do Cliente/Fornecedor
			fecha("crsCl")
		Endif
		If Empty(Allt(ADLOG.Ncont))
			Messagebox("Linha Nº (" + Recno("adlog") + ") do ficheiro contem Nº contribuinte vazio. Confirme p.f.", 0, "Alerta")
		Endif
		cSqlCL=""
		cSqlCL = cSqlCL + "Select * from "+ FlagInsert2 + " where no = " + Allt(ADLOG.Ncont) + " and inactivo=0"
		If u_sqlexec(cSqlCL,"CrsCL")
			If Reccount("crscl") < 1
				If Pergunta("Erro na pesquisa do cliente/fornecedor com contribuinte (" + Allt(ADLOG.Ncont) + ") .Pertende ver a pesquisa? ", 0, "Alerta")
					mostrameisto("crsCL")
				Endif
				Return .F.
			Endif
		Else
			Messagebox("Erro na Pesquisa do Cliente")
		Endif

		Erecapvalx = 0																								&& Define Recapitulativo
    lInsereML = .T.
    nDebML = Val(ADLOG.Deb)
    nCredML = Val(ADLOG.Cred)
    nDebEscML = Round(nDebML*200.482,2)
    nCredEscML = Round(nCredML*200.482,2)
    cOrcamML = Allt(ADLOG.Orcamento)
    cOrdemCML = Allt(ADLOG.OrdemC)
    cParesML = ""

    If Inlist(Left(Allt(ADLOG.Conta),3),"211","221","238")
      nRecAtualML = Recno("adlog")
      If Seek(nRecAtualML,"CrsMapaML","nRec")
        Goto CrsMapaML.nGrupo In "CrsAgrupaML"
        lInsereML = CrsAgrupaML.nPrimeiro == nRecAtualML
        nDebML = CrsAgrupaML.nDeb
        nCredML = CrsAgrupaML.nCred
        nDebEscML = CrsAgrupaML.nDebEsc
        nCredEscML = CrsAgrupaML.nCredEsc
        cOrcamML = CrsAgrupaML.Orcamento
        cOrdemCML = CrsAgrupaML.OrdemC
        cParesML = CrsAgrupaML.Pares
      Endif
      Select ADLOG
    Endif

		FlagRecap = 0
		If Left(ADLOG.Conta,3) == "211" Or Left(ADLOG.Conta,3) == "221"
			FlagRecap = 1

			If FlagInsert=="FC"
				RecapIns="F"

			Else
				RecapIns="C"
			Endif
			*If ADLOG.Dino == "13"
			*	If Val(ADLOG.Cred) > 0
			*		Erecapvalx = Val(ADLOG.Cred)*-1
			*	Else
			*		Erecapvalx =Val(ADLOG.Deb)*-1
			*	Endif
			*Else
			If nCredML > 0
				Erecapvalx = nCredML
			Else
				Erecapvalx = nDebML
			Endif
			*Endif
		Endif


		cFieldListL = ""
		cFieldListL = cFieldListL + "mlstamp,dostamp,dinome,dino,dilno,doctipo,docnome,adoc,data,mes,dia,conta,descricao,descritivo,edeb,deb,ecre,cre"
		cFieldListL = cFieldListL + ",erecapval,recapval,vemdoext,rubrica,cct,recapit,ncont,pncont,ordem,lordem,origem,basereg,ivareg"
		cFieldListL = cFieldListL + ",ousrinis,usrinis,ousrhora,usrhora,u_ordemc,u_orcam,u_clucro,u_cliprod,u_campanha,u_desc1,u_prazopgt,u_codiva"

		*****LOCKS IRS VALUE IF IT IS >0
		If Val(ADLOG.IrsFromFile) > 0
			cFieldListCc = cFieldListCc + ",virs,virsreg,evirs,evirsreg"
			FlagedIRS = 1
			ValIrs = Val(ADLOG.IrsFromFile)
		Endif

		cSqlL = "INSERT INTO ml (" + cFieldListL + ") VALUES ("
		cSqlL = cSqlL +  "'" + u_stamp() + "'"
		cSqlL = cSqlL + ",'" + InsertStamp + "'"
		cSqlL = cSqlL + ",'" + Allt(Crsdi.descricao) + "'"
		cSqlL = cSqlL + ","  + Allt(ADLOG.Dino) + ""
		cSqlL = cSqlL + ","  + astr(Iif(Crsdi.dilno = 0,1,Crsdi.dilno)) + ""
		cSqlL = cSqlL + ","  + Allt(ADLOG.Tipodoc) + ""
		cSqlL = cSqlL + ",'" + Allt(crsdc.docnome) + "'"
		cSqlL = cSqlL + ",'" + Allt(ADLOG.Adoc) + "'"
		cSqlL = cSqlL + ",'" + Allt(ADLOG.Dataven) + "'"
		cSqlL = cSqlL + ","  + Substr(ADLOG.Dataven,6,2) + ""
		cSqlL = cSqlL + ","  + Substr(ADLOG.Dataven,9,2) + ""


		cSqlL = cSqlL + ","  + Allt(ADLOG.Conta) + ""

		cSqlL = cSqlL + ",'" + Allt(crspc.descricao) + "'"

		cSqlL = cSqlL + ",'" + Allt(Strtran(ADLOG.DescriMov,"'","")) + "'"



		cSqlL = cSqlL + ","  + Allt(Strtran(astr(nDebML),',','.')) + ""
		cSqlL = cSqlL + ","  + Allt(Strtran(astr(nDebEscML),',','.')) + ""



		cSqlL = cSqlL + ","  + Allt(Strtran(astr(nCredML),',','.')) + ""
		cSqlL = cSqlL + ","  + Allt(Strtran(astr(nCredEscML),',','.')) + ""




		cSqlL = cSqlL + ","  + Allt(Strtran(astr(Erecapvalx),',','.')) + ""
		cSqlL = cSqlL + ","  + Allt(Strtran(astr(Iif(nCredML > 0,nCredEscML,nDebEscML)),',','.')) + ""
		cSqlL = cSqlL + ",1"
		cSqlL = cSqlL + ",''" 																	&& rubrica ??
		cSqlL = cSqlL + ",'" + Allt(ADLOG.cCusto) + "'"
		cSqlL = cSqlL + ",'" + Allt(RecapIns)+ "'"
		cSqlL = cSqlL + ",'" + Allt(crscl.Ncont)+ "'"
		cSqlL = cSqlL + ",'" + Allt(crscl.pncont) + "'"
		cSqlL = cSqlL + "," + astr(Ordem) + ""																		&& ordem??
		cSqlL = cSqlL + ","  + astr(lOrdem) + ""
		cSqlL = cSqlL + ",'" + "DO" + "'"
		cSqlL = cSqlL + ","  + Iif(crspc.basereg,"1","0") + ""
		cSqlL = cSqlL + ","  + Iif(crspc.ivareg,"1","0") + ""
		cSqlL = cSqlL + ",'" + cUser + "'"
		cSqlL = cSqlL + ",'" + cUser + "'"
		cSqlL = cSqlL + ",'" + cTime + "'"
		cSqlL = cSqlL + ",'" + cTime + "'"
		cSqlL = cSqlL + ",'" + Allt(Strtran(cOrdemCML,"'","''")) + "'"
		cSqlL = cSqlL + ",'" + Allt(Strtran(cOrcamML,"'","''")) + "'"
		cSqlL = cSqlL + ",''"
		cSqlL = cSqlL + ",''"
		cSqlL = cSqlL + ",''"
		cSqlL = cSqlL + ",'" + Allt(Strtran(cParesML,"'","''")) + "'"
		cSqlL = cSqlL + ",'" + Allt(Prazopg2) + "'"
		cSqlL = cSqlL + ",''"
		cSqlL = cSqlL + ")"

		If lInsereML
			If u_sqlexec(cSqlL)
				FlagRecap = 0
				RecapIns=""
				**Messagebox("sucesso")
			Else
				*Strtofile(cSqlL,"C:\test\sql.txt")
				Messagebox("Erro ao Inserir Linha no documento contabilistico." , 16,"Alerta")
			Endif
		Else
			FlagRecap = 0
			RecapIns = ""
		Endif
	Endif

	If ValidaDoc == ADLOG.Adoc	And ValidaNcont == ADLOG.Ncont

		If FlagInsert == "FC" 																																&&Trata Anexos
			If Allt(crsdc.docnome) == "V/ NC Produção"
				Flaged = 1
				If crspc.basereg = .T.
					valorbasereg = valorbasereg+ Val(ADLOG.Cred)
				Endif
				If crspc.ivareg = .T.
					valorivareg =  valorivareg + Val(ADLOG.Cred)
				Endif
			Endif

		Else
			If Allt(crsdc.docnome) == "N/ NC Produção"
				Flaged = 2
				If crspc.basereg = .T.
					valorbasereg = valorbasereg + Val(ADLOG.Deb)
				Endif
				If crspc.ivareg = .T.
					valorivareg = valorivareg + Val(ADLOG.Deb)
				Endif
			Endif
		Endif

	Endif

	If (ValidaDoc != ADLOG.Adoc Or ValidaNcont != ADLOG.Ncont) Or  (Recno("adlog") = Reccount("adlog"))												&& INSERT DO E CC/FC
    If ValidaDoc != ADLOG.Adoc Or ValidaNcont != ADLOG.Ncont
      Skip -1 In ADLOG
    Endif

		cFieldListC = "dostamp,dinome,dino,dilno,doctipo,docnome,adoc,data,mes,dia,ano,memissao,datadiva,pncont,ncont,ousrinis,usrinis,ousrhora,usrhora,u_ficheiro,u_arquivo"
		If Flaged=1
			cFieldListC = cFieldListC + ",anexo41,eivaes,ebasees"
		Endif

		If Flaged = 2
			cFieldListC = cFieldListC + ",tiporeg,eivasp,ebasesp"
		Endif
		cSqlC = "INSERT INTO do (" + cFieldListC + ") VALUES ("
		cSqlC = cSqlC +  "'" + InsertStamp + "'"
		cSqlC = cSqlC + ",'" + Allt(Crsdi.descricao) + "'"
		cSqlC = cSqlC + ","  + Allt(ADLOG.Dino) + ""
		cSqlC = cSqlC + ","  + astr(Iif(Crsdi.dilno = 0,1,Crsdi.dilno)) + ""
		cSqlC = cSqlC + ","  + Allt(ADLOG.Tipodoc) + ""
		cSqlC = cSqlC + ",'" + Allt(crsdc.docnome) + "'"
		cSqlC = cSqlC + ",'" + Allt(ADLOG.Adoc) + "'"
		cSqlC = cSqlC + ",'" + Allt(ADLOG.Dataven) + "'"
		cSqlC = cSqlC + ","  + Substr(Allt(ADLOG.Dataven),6,2) + ""
		cSqlC = cSqlC + ","  + Substr(Allt(ADLOG.Dataven),9,2) + ""
		cSqlC = cSqlC + ","  + Substr(Allt(ADLOG.Dataven),1,4) + ""
		cSqlC = cSqlC + ",'" + Allt(ADLOG.Moeda) + "'"
		cSqlC = cSqlC + ",'" + Allt(ADLOG.Dataven) + "'"
		cSqlC = cSqlC + ",'" + Allt(crscl.pncont) + "'"
		cSqlC = cSqlC + ",'" + Allt(crscl.Ncont) + "'"
		cSqlC = cSqlC + ",'" + cUser + "'"
		cSqlC = cSqlC + ",'" + cUser + "'"
		cSqlC = cSqlC + ",'" + cTime + "'"
		cSqlC = cSqlC + ",'" + cTime + "'"
		cSqlC = cSqlC + ",'" + Allt(cFicheiro) + "'"
		cSqlC = cSqlC + ",'" + Right('00'+Alltrim(ADLOG.Dino),2) + Substr(ADLOG.Dataven,3,2) + Right('000000'+astr(Iif(Crsdi.dilno = 0,1,Crsdi.dilno)),6) + "'"

		If Flaged = 1
			cSqlC = cSqlC + ",'78º, nº 4'," + Strtran(astr(valorivareg),",",".") + "," + Strtran(astr(valorbasereg),",",".")
		Else
			If Flaged = 2
				cSqlC = cSqlC + ",'78º, nº 2',"  +Strtran(astr(valorivareg),",",".") + "," + Strtran(astr(valorbasereg),",",".")
			Endif
		Endif
		cSqlC = cSqlC + ")"
		If u_sqlexec(cSqlC)
			Flaged = 0
			valorbasereg = 0
			valorivareg = 0
			Ordem = 0
			lOrdem = 0
			**Messagebox("sucesso DO")
			*****************************UPDATE TOTAIS
			cSqlZ = "UPDATE do SET "
			cSqlZ = cSqlZ + " ecrefin=(SELECT SUM(ecre) FROM ml WHERE dostamp='" + InsertStamp + "')"
			cSqlZ = cSqlZ + ", crefin=(SELECT SUM(cre)  FROM ml WHERE dostamp='" + InsertStamp + "')"
			cSqlZ = cSqlZ + ",edebfin=(SELECT SUM(edeb) FROM ml WHERE dostamp='" + InsertStamp + "')"
			cSqlZ = cSqlZ + ", debfin=(SELECT SUM(deb)  FROM ml WHERE dostamp='" + InsertStamp + "')"
			cSqlZ = cSqlZ + " WHERE dostamp='" + InsertStamp + "'"
			If u_sqlexec(cSqlZ)
				If Used("crscm")
					fecha("crscm")
				Endif
				cSqlCM = ""
				cSqlCM = "Select * from cm1 where u_codext = '" + ADLOG.Tipodoc +"'"
				u_sqlexec(cSqlCM,"CrsCM")


				If Used("crsconta")
					fecha("crsconta")
				Endif

				cSQlConta=""
				cSQlConta = cSQlConta + "Select top 1 * from ml where ml.dostamp ='" + InsertStamp + "' and ( left(conta,3)='221' or left(conta,3)='211' or left(conta,3)='238') order by ordem"
				If  u_sqlexec(cSQlConta,"CrsConta")
				Else
					*Strtofile(cSQlConta,"C:\test\test.txt")
				Endif
				Go Top In"crsconta"
				cContaCC = Allt(Strtran(crsconta.Conta,"'","''"))

        If Used("crscontatot")
          fecha("crscontatot")
        Endif
        cSqlContaTot = ""
        cSqlContaTot = cSqlContaTot + "Select sum(edeb) as edeb,sum(deb) as deb,sum(ecre) as ecre,sum(cre) as cre from ml where ml.dostamp ='" + InsertStamp + "' and conta='" + cContaCC + "'"
        If !u_sqlexec(cSqlContaTot,"CrsContaTot")
          Messagebox("Erro ao totalizar a conta corrente do documento.",16,"Alerta")
          Return
        Endif
				***

				cSQlConta2=""
				cSQlConta2 = cSQlConta2 + "Select * from ml where ml.dostamp ='" + InsertStamp + "' and  left(conta,3)='242'"
				If  u_sqlexec(cSQlConta2,"CrsConta2")
					If Reccount("CrsConta2") > 0 And FlagedIRS=0
						FlagedIRS = 1
						cFieldListCc = cFieldListCc + ",virs,virsreg,evirs,evirsreg"
						If ml.edeb <> 0
							ValIrs= crsconta2.edeb
						Else
							ValIrs = crsconta2.ecre
						Endif
					Endif
				Endif

				If Right(cFieldListCc,5) =="estab"

				Else

					If Right(cFieldListCc,33) == "estab,virs,virsreg,evirs,evirsreg"
						cFieldListCc = Strtran(cFieldListCc,",estab,virs,virsreg,evirs,evirsreg",",virs,virsreg,evirs,evirsreg,estab")

					Else

						cFieldListCc = cFieldListCc + ",estab"
					Endif



				Endif

				If FlagedIRS=0 And Right(cFieldListCc,33) == "virs,virsreg,evirs,evirsreg,estab"
					cFieldListCc = Strtran(cFieldListCc,"virs,virsreg,evirs,evirsreg,estab","estab")
				Else

				Endif

				If FlagedIRS = 1 And Right (cFieldListCc,61) == "virs,virsreg,evirs,evirsreg,virs,virsreg,evirs,evirsreg,estab"
					cFieldListCc = Strtran(cFieldListCc, "virs,virsreg,evirs,evirsreg,estab","estab")
				Endif

				cSql = "INSERT INTO " + FlagInsert+ " (" + cFieldListCc + ") VALUES ("
				cSql = cSql +  "'" + InsertStamp + "'"
				If FlagInsert == "FC"
					cSql = cSql + ",'"  + Allt(ADLOG.Adoc)  + "'"
				Else
					cSql = cSql + ","  + Allt(ADLOG.Adoc) + ""
				Endif

				cSql = cSql + ",'" + Allt(ADLOG.Dataven) + "'"

				cDataVencimento = Substr(ADLOG.Data,9,2) + "." + Substr(ADLOG.Data,6,2) +"." + Substr(ADLOG.Data,1,4)
				cDataVencimento = Ctod(cDataVencimento) + Val(Prazopg2)
				cDataVencimento = Dtoc(cDataVencimento)
				cDataVencimento = Substr(Allt(cDataVencimento),7,4) + "-" + Substr(Allt(cDataVencimento),4,2) + "-" +Substr(Allt(cDataVencimento),1,2)

				cSql = cSql + ",'" + Allt(cDataVencimento) + "'"                   &&ALTERAR DATA VENCIMENTO
				cSql = cSql + ","  + astr(crsCM.cm) + ""
				cSql = cSql + ",'" + Allt(crsCM.cmdesc) + "'"
				cSql = cSql + ",'" + FlagInsert + "'"
				cSql = cSql + ",'DO'"
				cSql = cSql + ",'" + Allt(ADLOG.Moeda)+ "'"
				cSql = cSql + ","  + astr(crscl.no) + ""
				cSql = cSql + ",'" + Allt(Strtran(crscl.Nome,"'","''")) + "'"

				If crscontatot.edeb > 0
					cSql = cSql + ","  + Strtran(astr(crscontatot.edeb),",",".") + ""
					cSql = cSql + ","  + Strtran(astr(crscontatot.deb),',','.') + ""
				Else
					cSql = cSql + ",0"
					cSql = cSql + ",0"
				Endif

				If crscontatot.ecre > 0

					cSql = cSql + ","  + Strtran(astr(crscontatot.ecre),",",".") + ""
					cSql = cSql + ","  + Strtran(astr(crscontatot.cre),',','.') + ""
				Else
					cSql = cSql + ",0"
					cSql = cSql + ",0"
				Endif
				cSql = cSql + ",'" + Prazopg2 + "'"
				cSql = cSql + ",''"
				cSql = cSql + ",'" + astr(crscl.pais) + "'"
				cSql = cSql + ",'"   +  Allt(crsconta.descritivo) + "-" + Allt(crsconta.u_orcam) + "'"
				cSql = cSql + ",''"
				cSql = cSql + ",1"
				cSql = cSql + ",''"
				cSql = cSql + ",''"
				cSql = cSql + "," + Iif(Allt(crscl.pncont) == "PT", "0", "1")
				nRecAtualRefs = Recno("adlog")
				cDocRefs = Allt(ADLOG.Adoc)
				cNcontRefs = Allt(ADLOG.Ncont)
				Select ADLOG
				Go Top In "adlog"
				Scan
					If Allt(ADLOG.Adoc) == cDocRefs And Allt(ADLOG.Ncont) == cNcontRefs
						If !Empty(Allt(ADLOG.Orcamento)) And ;
							Atc(";" + Allt(ADLOG.Orcamento) + ";",";" + StrOrcamento) = 0
							StrOrcamento = StrOrcamento + Allt(ADLOG.Orcamento) + ";"
						Endif
						If !Empty(Allt(ADLOG.OrdemC)) And ;
							Atc(";" + Allt(ADLOG.OrdemC) + ";",";" + StrOrdemCompra) = 0
							StrOrdemCompra = StrOrdemCompra + Allt(ADLOG.OrdemC) + ";"
						Endif
					Endif
				Endscan
				Goto nRecAtualRefs In "adlog"

				cSql = cSql + ",'" + Allt(Strtran(StrOrcamento,"'","''")) + "'"
				cSql = cSql + ",'" + Allt(Strtran(StrOrdemCompra,"'","''")) + "'"

				cSql = cSql + ",'" + Allt(crsconta.Conta) + "'"



				cSql = cSql + ","  + astr(cVarxb) + ""
				cSql = cSql + ",'" + Right('00'+Alltrim(ADLOG.Dino),2) +Substr(ADLOG.Dataven,3,2) + Right('000000'+astr(Iif(Crsdi.dilno = 0,1,Crsdi.dilno)),6) + "'"
				cSql = cSql + ",'" + ADLOG.Data + "'"
				cSql = cSql + ",'" + cUser + "'"
				cSql = cSql + ",'" + cUser + "'"
				cSql = cSql + ",'" + cTime + "'"
				cSql = cSql + ",'" + cTime + "'"

				If FlagedIRS = 1
					cSql = cSql + "," + Strtran(astr(ValIrs*200.482, 18, 2),',','.')
					cSql = cSql + "," + Strtran(astr(0),',','.')
					cSql = cSql + "," + Strtran(astr(ValIrs),',','.')
					cSql = cSql + "," + Strtran(astr(0),',','.')
				Else
					If At(cFieldListCc,"evirs") >0
						cSql = cSql + ",0"
						cSql = cSql + ",0"
						cSql = cSql + ",0"
						cSql = cSql + ",0"
					Endif
				Endif

				***													&& Get estab (Alteração Aqui)
				If Used("crsexec")
					fecha("crsexec")
				Endif

				If Left(Upper(cFicheiro),1) == "C"
					cExec = ""
					cExec = cExec + "Select top 1 * from fl where conta ='" + Allt(crsconta.Conta) + "' AND inactivo = 0 order by estab asc"
					u_sqlexec(cExec,"CrsExec")
				Else
					cExec = ""
					cExec = cExec + "Select top 1 * from cl where conta ='" + Allt(crsconta.Conta) + "' AND inactivo = 0 order by estab asc"
					u_sqlexec(cExec,"CrsExec")
				Endif

				If Used("CrsExec") And Reccount("CrsExec") > 0
					cSql = cSql + "," + astr(crsexec.estab)
				Else
					cSql = cSql + ",0" && Assume estab 0 se não encontrar a ficha ou se estiver inativa
				Endif

				cSql = cSql + ")"



				If u_sqlexec(cSql)
					FlagedIRS = 0
					cFieldListCc = Substr(cFieldListCc,1,331)
					cVarxb = 0
					NrMPDocs = 0
					CheckMPDocs = .T.
					NrDocsValidosMP = 0

					StrOrdemCompra =""
					StrOrcamento = ""
					InsertStamp = u_stamp()
					If Recno("adlog") <> Reccount("adlog")
						**Messagebox("switch")
						InsertCC = 1
					Endif
					**Messagebox("SUCESSO CONTA CORRENTE")
				Else

					Strtofile(cSql,"C:\test\sql.txt")
					**Messagebox("REBENTOU CONTA CORRENTE")
					Messagebox("Ocorreu um erro a criar o documento na conta corrente. Confirme p.f. o ficheiro de importação!","Erro",16)
					Return
				Endif

			Endif
		Else
			*Strtofile(cSqlC,"C:\test\sql.txt")
			**Messagebox("DO ERRO INSERT")
			Messagebox("Ocorreu um erro a criar o documento na contabilidade. Confirme p.f. o ficheiro de importação!","Erro",16)
			Return
		Endif

	Endif

	Skip In "adlog"
Enddo


Go Top In "adlog"
**************************************************************																							&& Trata Analitica

cAnalitica =""
cAnalitica = cAnalitica + "Select * from ml "
cAnalitica = cAnalitica + " inner join do on do.dostamp = ml.dostamp "
cAnalitica = cAnalitica + " Where left(ml.conta,1) in ('6','7')"
cAnalitica = cAnalitica + " and do.u_ficheiro like '" + cFicheiro +"'"

u_sqlexec(cAnalitica,"CrsAnalitica")

If Reccount("crsanalitica") >0
	Go Top In "crsanalitica"
	Do While !Eof("crsanalitica")
		If Used ("crsX")
			fecha("crsX")
		Endif
		cSQlx = "Select * from pc where conta = '" + Allt(crsanalitica.Conta) +"' and ano = " + Left(ADLOG.Dataven,4)
		u_sqlexec(cSQlx,"CrsX")
		If Reccount("crsX") = 1
			If !Empty(CrsX.crcr) And !Empty(CrsX.crdb) And !Empty(CrsX.dbdb) And !Empty(CrsX.dbcr)


				Select "crsanalitica"
				Scatter Memvar
				cSql = "SELECT * FROM ml WHERE conta=''"
				If u_sqlexec(cSql,"CrsML")
					If criaupdatecursor("CrsML","ml","mlstamp")

						m.mlstamp = u_stamp()
						m.basereg = .F.
						m.ivareg = .F.
						m.Ordem = m.Ordem + 1
						m.lOrdem = m.lOrdem + 1
						If crsanalitica.ecre<>0
							m.conta = CrsX.crcr
							nValor=crsanalitica.ecre
						Else
							m.conta= CrsX.dbdb
							nValor=crsanalitica.edeb
						Endif

						If Used("CrsFindConta")
							fecha("CrsFindConta")
						Endif
						cSqlZ= "SELECT descricao FROM pc WHERE ano=" + Allt(Str(Year(crsanalitica.Data))) + " and conta='" + m.conta + "'"

						If u_sqlexec(cSqlZ, "CrsFindConta")
							If Reccount("CrsFindConta") = 1
								If !Empty(CrsFindConta.descricao)
									m.descricao = CrsFindConta.descricao
								Else
									Messagebox("Conta " + m.conta + " não encontrada (1)")
									m.descricao = ""
								Endif
							Else
								Messagebox("Conta " + m.conta + " não encontrada (2)")
							Endif
						Else
							Messagebox("Conta " + m.conta + " não encontrada (3)")
						Endif

						Select "crsML"
						Append Blank In "crsML"
						Gather Memvar

						m.mlstamp=u_stamp()
						m.Ordem = m.Ordem + 1
						m.lOrdem = m.lOrdem + 1
						m.basereg = .F.
						m.ivareg = .F.

						If crsanalitica.ecre <> 0
							m.conta = CrsX.crdb
							m.descricao = "Conta Balanceamento"
							m.edeb = m.ecre
							m.Deb = Round(m.edeb*200.482,2)
							m.ecre=0
							m.cre=0
						Else
							m.conta = CrsX.dbcr
							m.ecre = m.edeb
							m.cre = Round(m.ecre*200.482,2)
							m.edeb=0
							m.Deb=0
						Endif
						Append Blank In "crsML"
						Gather Memvar
						**********																														&& GRAVA CONTA 9000

						If u_tabupdate(.T.,.T.,"crsML")
							** Foi enviado com sucesso.
							Messagebox("Actualização de classe analitica efectuada para a conta " + Allt(crsanalitica.Conta) + ".", 0, "Informação", 1000)

							fecha("crsDO")
							cSql = "select * from do where dostamp='" + crsanalitica.dostamp + "'"
							If u_sqlexec(cSql, "crsDO")
								If criaupdatecursor("crsDO","do","dostamp")
									Select "crsDO"
									Replace crsDO.ecrefin With crsDO.ecrefin + nValor In "crsDO"
									Replace crsDO.edebfin With crsDO.edebfin + nValor In "crsDO"
									Replace crsDO.crefin With crsDO.crefin + Round(nValor*200.482,2) In "crsDO"
									Replace crsDO.debfin With crsDO.debfin + Round(nValor*200.482,2) In "crsDO"

									If u_tabupdate(.T.,.T.,"crsDO")
										** Foi enviado com sucesso.
										*			Messagebox("Actualização de totais efetuada.", 0, "Informação", 1000)
									Else
										** Cancelamos os dados introduzidos
										Tablerevert(.T.,"crsDO")
										Messagebox("Erro ao gravar os totais.", 0, "Informação")
									Endif
								Endif
							Endif
						Else
							** Cancelamos os dados introduzidos
							Tablerevert(.T.,"crsML")
							Messagebox("Erro ao gravar os dados de classe analitica.", 0, "Informação")
						Endif
					Endif
				Endif
			Endif
		Endif
		Skip In "crsanalitica"
	Enddo
Endif

***********
Run Copy &ImportFile3
If File(cDest)
	Run del &ImportFile2
Endif




&& FIM ANALITICA
*Copy File "\\lismewapp001\Common\Legacy\PHC\EXPORTADOS\ " + Justfname(ImportFile) To "\\lismewapp001\Common\Legacy\PHC\EXPORTADOS\IMPORTADOS\ " + Justfname(ImportFile)
*Rename  &ImportFile  To   &cDest

*If File("\\lismewapp001\Common\Legacy\PHC\EXPORTADOS\IMPORTADOS\ " + Justfname(ImportFile))
*	Delete File "\\lismewapp001\Common\Legacy\PHC\EXPORTADOS\ " + Justfname(ImportFile)
*Endif

*Rename "\\lismewapp001\Common\Legacy\PHC\EXPORTADOS\" + Justfname(ImportFile) To "\\lismewapp001\Common\Legacy\PHC\EXPORTADOS\IMPORTADOS\" + Justfname(ImportFile)
Messagebox("Todos os documentos foram importados com sucesso","Informação",64)
