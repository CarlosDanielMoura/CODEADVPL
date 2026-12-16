#Include "TOTVS.CH"
#include 'topconn.ch'
#include 'tbiconn.ch'

/*/{Protheus.doc} PPM37001
Schedule responsavel por selecionar os titulos para a carta resgate no Protheus
@type function
@version 1.0
@author Jair Matos
@since 02/05/2025
@param aParam, array, array de empresa e filial logados
/*/
User Function PPM37001(aParam)

	Local cCodEmp   := ""

	PREPARE ENVIRONMENT EMPRESA "01" FILIAL "01020011"

	CONOUT("Inicio Job Carta Resgate")

	if GetRemoteType() == -1
		if Type("cFilAnt") == "C" .and. TCIsConnected()
			ConOut("Ambiente Protheus aberto e pronto para uso.")
		else
			RpcSetType(3)
			RpcSetEnv(aParam[1], aParam[2])
		endif
	endif

	If aParam ==Nil
		cCodEmp	:= cEmpant
		cCodFil := cFilAnt
	Else
		cCodEmp	:= aParam[1]
	EndIf

	If LockByName("PPM37001"+cCodEmp+cCodFil,.T.,.T.,.T.)

		fSeekTit()

		CONOUT("Fim Job Carta Resgate")
		rpcClearEnv()

		UnLockByName("PPM37001"+cCodEmp+cCodFil,.T.,.T.,.T.)
	Endif

	RESET ENVIRONMENT

Return

/*
Grava os dados da consulta dos titulos via Execauto u_PMN36906 - historico tabela Z12.
*/
Static Function fGrvZ12(aDados)
	Local nY				:= 0
	Local cMsg				:= ""
	Local aLog				:= {}
	Local nOpc          	:= 3
	Local aArea				:= getarea()
	Private lMsHelpAuto 	:= .F.
	Private lMsErroAuto 	:= .T.
	Private lAutoErrNoFile	:= .T.

	MSExecAuto({|x,y| u_PMN36906(x,y)}, aDados,nOpc)

	If lMsErroAuto
		aLog        := GetAutoGRLog()
		For nY := 1 To Len(aLog)
			cMsg += aLog[nY] +CRLF
		Next nY
	Endif

	RestArea(aArea)

Return cMsg
/*
Grava os dados da consulta dos titulos via Execauto u_PMN3706 - historico tabela Z14.
*/
Static Function fGrvZ14(aDados)
	Local nY				:= 0
	Local cMsg				:= ""
	Local aLog				:= {}
	Local nOpc          	:= 3
	Local aArea				:= getarea()
	Private lMsHelpAuto 	:= .F.
	Private lMsErroAuto 	:= .T.
	Private lAutoErrNoFile	:= .T.

	MSExecAuto({|x,y| u_PMN37006(x,y)}, aDados,nOpc)

	If lMsErroAuto
		aLog        := GetAutoGRLog()
		For nY := 1 To Len(aLog)
			cMsg += aLog[nY] +CRLF
		Next nY
	Endif

	RestArea(aArea)

Return cMsg

/*
Função que faz a busca dos titulos do FIDC conforme regras.
*/
Static Function fSeekTit()

	Local cMensRet  := ""
	Local cAliasSE1 := ""
	Local cQuery    := ""
	Local cCodCarta := ""
	Local aDados 	:= {}
	Local nDiasVcto := GetNewPar("HP_NDVCTO",4)

	cAliasSE1 := GetNextAlias()
	cQuery := " SELECT E1_FILIAL, E1_PREFIXO, E1_NUM, E1_CLIENTE, E1_LOJA,E1_NUMNOTA, E1_PARCELA, "	+ CRLF
	cQuery += " E1_TIPO, E1_VENCTO, E1_VALOR, E1_FIDC, D2_COD, D2_DOC, D2_SERIE, D2_ITEM, B1_DESC, "+ CRLF
	cQuery += " A1_XPCAPIT,  A1_XFDICVE, VV1_CHASSI "												+ CRLF
	cQuery += " FROM "+RetSqlName("SE1")+" SE1 "													+ CRLF
	cQuery += " INNER JOIN "+RetSqlName("SA1")+" SA1 ON A1_FILIAL = '" + xFilial("SA1") + "' "		+ CRLF
	cQuery += " AND  SA1.A1_COD = SE1.E1_CLIENTE AND SA1.A1_LOJA=SE1.E1_LOJA "						+ CRLF
	cQuery += " AND SA1.A1_XFDICVE<> '' AND A1_XPCAPIT <> '' "										+ CRLF
	cQuery += " AND SA1.D_E_L_E_T_ = ' ' "															+ CRLF
	cQuery += " INNER JOIN "+RetSqlName("SD2")+" SD2 ON D2_FILIAL = E1_FILIAL "						+ CRLF
	cQuery += " AND  SD2.D2_DOC = SE1.E1_NUMNOTA AND SD2.D2_LOJA=SE1.E1_LOJA "						+ CRLF
	cQuery += " AND  SD2.D2_CLIENTE = SE1.E1_CLIENTE AND SD2.D_E_L_E_T_ = ' ' "						+ CRLF
	cQuery += " INNER JOIN "+RetSqlName("Z13")+" Z13 ON Z13_FILIAL = E1_FILIAL "					+ CRLF
	cQuery += " AND Z13_DOC = A1_XPCAPIT AND D2_COD NOT IN( Z13_PRODUT) AND Z13.D_E_L_E_T_ = ' '"   + CRLF
	cQuery += " INNER JOIN "+RetSqlName("SB1")+" SB1 ON B1_FILIAL = '" + xFilial("SB1") + "' "		+ CRLF
	cQuery += " AND B1_COD = D2_COD AND SB1.D_E_L_E_T_ = ' ' "										+ CRLF
	cQuery += " INNER JOIN "+RetSqlName("VV0")+" VV0 ON VV0_FILIAL = D2_FILIAL "					+ CRLF
	cQuery += " AND VV0_NUMNFI = D2_DOC AND VV0_SERNFI = D2_SERIE AND VV0.D_E_L_E_T_ = ' ' "		+ CRLF
	cQuery += " INNER JOIN "+RetSqlName("VV1")+" VV1 ON VV1_FILSAI = VV0_FILIAL "					+ CRLF
	cQuery += " AND VV1_NUMTRA= VV0_NUMTRA AND VV1.D_E_L_E_T_ = ' ' "								+ CRLF
	cQuery += " WHERE E1_FILIAL = '" + xFilial("SE1") + "' "										+ CRLF
	cQuery += " AND SE1.E1_BAIXA = '' "																+ CRLF
	cQuery += " AND SE1.E1_VENCTO = '"+Dtos(Date()+nDiasVcto)+"'"									+ CRLF
	cQuery += " AND SE1.D_E_L_E_T_ = ' ' "															+ CRLF
	cQuery += " AND SE1.E1_PREFIXO NOT IN ('R  ', 'RJ ') "                                          + CRLF
	cQuery += " AND NOT EXISTS(SELECT * FROM "+RetSqlName("Z12")+" Z12 WHERE Z12.D_E_L_E_T_ = ' ' " + CRLF
	cQuery += " AND Z12_FILIAL= D2_FILIAL AND Z12_DOC=D2_DOC AND Z12_SERIE=D2_SERIE		" 			+ CRLF
	cQuery += " AND Z12_CLIENT= E1_CLIENTE AND Z12_LOJA=E1_LOJA)						" 			+ CRLF
	cQuery += " ORDER BY SE1.E1_FIDC "																+ CRLF

	cQuery := ChangeQuery(cQuery)

	cAliasSE1  := MPSysOpenQuery(cQuery)

	If ( (cAliasSE1)->(!EOF()) )

		While !(cAliasSE1)->(Eof())

			dbselectarea("Z12")
			Z12->(dbSetOrder(1))
			If	!Z12->(dbSeek(FWxFilial("Z12") + (cAliasSE1)->E1_NUMNOTA +(cAliasSE1)->D2_SERIE + (cAliasSE1)->E1_CLIENTE + (cAliasSE1)->E1_LOJA))
				aDados := {}
				cCodCarta := GetSxeNum("Z12","Z12_CODCRE")

				aAdd(aDados, {"Z12_FILIAL",   (cAliasSE1)->E1_FILIAL})
				aAdd(aDados, {"Z12_DOC",      (cAliasSE1)->E1_NUMNOTA})
				aAdd(aDados, {"Z12_SERIE",    (cAliasSE1)->D2_SERIE})
				aAdd(aDados, {"Z12_CLIENT",   (cAliasSE1)->E1_CLIENTE})
				aAdd(aDados, {"Z12_LOJA",     (cAliasSE1)->E1_LOJA})
				aAdd(aDados, {"Z12_PREFIX",   (cAliasSE1)->E1_PREFIXO})
				aAdd(aDados, {"Z12_NUMERO",   (cAliasSE1)->E1_NUM})
				aAdd(aDados, {"Z12_PARCEL",   (cAliasSE1)->E1_PARCELA})
				aAdd(aDados, {"Z12_TIPO",     (cAliasSE1)->E1_TIPO})
				aAdd(aDados, {"Z12_PRODUT",   (cAliasSE1)->D2_COD})
				aAdd(aDados, {"Z12_INTEGR",   "5"})
				aAdd(aDados, {"Z12_FIDC",     "1"})
				aAdd(aDados, {"Z12_SERVIC",   "1"})
				aAdd(aDados, {"Z12_DTINC",    Date()})
				aAdd(aDados, {"Z12_HRINC",    left(Time(),5)})
				aAdd(aDados, {"Z12_USER",     __cUserId})
				aAdd(aDados, {"Z12_CODCRE",     cCodCarta})

				cMensRet := fGrvZ12(aDados)

				if cMensRet==""
					ConfirmSX8()
					aDados := {}

					aAdd(aDados, {"Z14_FILIAL", (cAliasSE1)->E1_FILIAL})
					aAdd(aDados, {"Z14_CODRES", cCodCarta})
					aAdd(aDados, {"Z14_DESRES", "CARTA RESGATE"})
					aAdd(aDados, {"Z14_TIPO",   "1"})
					aAdd(aDados, {"Z14_CODFID", (cAliasSE1)->A1_XFDICVE})
					aAdd(aDados, {"Z14_CODPLA", (cAliasSE1)->A1_XPCAPIT})
					aAdd(aDados, {"Z14_CODCLI", (cAliasSE1)->E1_CLIENTE})
					aAdd(aDados, {"Z14_STATUS", "D"})
					aAdd(aDados, {"Z14_CHASSI",	Alltrim((cAliasSE1)->VV1_CHASSI)})
					aAdd(aDados, {"Z14_NUM",   	(cAliasSE1)->E1_NUM})
					aAdd(aDados, {"Z14_DTVEN",  STOD((cAliasSE1)->E1_VENCTO)})
					aAdd(aDados, {"Z14_VALOR",  (cAliasSE1)->E1_VALOR})
					aAdd(aDados, {"Z14_NF",   	(cAliasSE1)->D2_DOC})
					aAdd(aDados, {"Z14_ITEM",   (cAliasSE1)->D2_ITEM})
					aAdd(aDados, {"Z14_DESC",   (cAliasSE1)->B1_DESC})

					fGrvZ14(aDados)

				EndIf

			Endif

			(cAliasSE1)->(dbSkip())

		EndDo

	endif

	(cAliasSE1)->(dbCloseArea())

Return
