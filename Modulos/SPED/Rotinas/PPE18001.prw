#include 'protheus.ch'
#include 'RPTDEF.ch'
#include "Totvs.ch"
#include "TopConn.ch"
#include "FWPrintSetup.ch"
#include "Rwmake.ch"
#include "TbiConn.CH"
#include "APWIZARD.CH"
#include "FILEIO.CH"
#include "parmtype.ch"
#include "fileio.ch"

/*/PPE18001
Entrada para geração de DANFEs no monitoramento SEFAZ
@version 1.0.0
/*/
User Function PPE18001()
	Local cNota       := AllTrim(ParamIXB[1])
	Local cSerie      := AllTrim(ParamIXB[2])
	Local cCodCliente := ParamIXB[5]
	Local cLoja       := ParamIXB[6]
	Local cPastServ   := '\hpe_data\notas\'
	Local cDirApi     := ''

	If (!Empty(cSerie))
		lRetorno := fCriaPasta(cPastServ + cSerie)
		If lRetorno
			cDirApi := cPastServ + cSerie + '\'
			GeraDanfe({cNota}, cSerie, cCodCliente, cLoja, cDirApi)
		EndIf
	EndIf

Return Nil

/*/
	Função que gera o PDF da DANFE no diretório especificado.
/*/
Static Function GeraDanfe(aAux, cSerie, cCodCliente, cLoja, cDirServidor)
	Local aArea       		:= FwGetArea()
	Local cIdent      		:= RetIdEnti()
	Local cArquivo    		:= AllTrim(aAux[1]) + "_" + DToS(Date()) + "_" + StrTran(Time(), ":", "")
	Local lEnd        		:= .F.
	Local dDataDe     		:= Date() - 365
	Local dDataAte    		:= Date() + 365
	Local nTamNota    		:= TamSX3("F2_DOC")[1]
	Local nTamSerie   		:= TamSX3("F2_SERIE")[1]
	Local aDados					:= {}
	Local cCnpj						:= ""
	Local cAssunto    		:= ""
	Local oDanfe
	Local lAdjustToLegacy := .F.
	Local lDisableSetup   := .T.
	Local cOp             := ""
	Local cEmail					:= ""
	Local cEmail3         := SuperGetMV("HP_180E3", .F., " ")
	Local cEmail24				:= SuperGetMV("HP_180E24", .F., " ")

	Default aAux := {}

	DbSelectArea("SF2")
	SF2->(DbSetOrder(11))
	If SF2->(DbSeek(xFilial("SF2") + cCodCliente + cLoja + PadR(aAux[1], nTamNota) + PadR(cSerie, nTamSerie)))
		if(SF2->F2_XIMPFLA == "S")
			SF2->(DbCloseArea())
			FwRestArea(aArea)
			Return
		EndIf

	EndIf
	SF2->(DbCloseArea())

	Pergunte("NFSIGW", .F.)
	MV_PAR01 := PadR(aAux[1], nTamNota)
	MV_PAR02 := PadR(aAux[1], nTamNota)
	MV_PAR03 := PadR(cSerie, nTamSerie)
	MV_PAR04 := 2
	MV_PAR05 := 1
	MV_PAR06 := 2
	MV_PAR07 := dDataDe
	MV_PAR08 := dDataAte

	oDanfe := FwMSPrinter():New(cArquivo, IMP_PDF, lAdjustToLegacy, cDirServidor, lDisableSetup, , , , , , , , )

	If oDanfe != Nil
		oDanfe:SetResolution(78)
		oDanfe:SetPortrait()
		oDanfe:SetPaperSize(9)
		oDanfe:SetMargin(60,60,60,60)
		oDanfe:cPathPDF := cDirServidor
		oDanfe:lServer := .T.
		oDanfe:lViewPDF := .F.
		oDanfe:lInJob := .T.

		u_DanfeProc(@oDanfe, @lEnd, cIdent, , , .F.)

		oDanfe:Print()
		FreeObj(oDanfe)


		If fInfo(@aDados)
			cCnpj := aDados[8]
			cIpRet := getCamImp(cCnpj, cSerie)
			If (!Empty(cIpRet))
				If (cSerie == "24" .OR. cSerie == "3")
					cOp := fbuscOp(aAux[1], cSerie)
					if (!Empty(cOp))
						If (cSerie == "24")
							cEmail := cEmail24
						ElseIf(cSerie ==  "3")
							cEmail := cEmail3
						EndIf
						cAssunto := 'NOTA ' + aAux[1] + ' SERIE ' + cSerie + ' ORDEM DE PRODUÇÃO ' + cOp
						u_STIPMAIL(cEmail, cAssunto, " ", cDirServidor + cArquivo + ".pdf", "")
					EndIf
				EndIf


				lRetorno := fImpDanfe(cIpRet, cDirServidor + cArquivo + ".pdf")
			EndIf
		EndIf

		If lRetorno
			DbSelectArea("SF2")
			SF2->(DbSetOrder(11))
			If SF2->(DbSeek(xFilial("SF2") + cCodCliente + cLoja + PadR(aAux[1], nTamNota) + PadR(cSerie, nTamSerie)))
				RecLock("SF2", .F.)
				SF2->F2_XIMPFLA := "S"
				MsUnlock()
			EndIf
			SF2->(DbCloseArea())

			fApagaDoc(cDirServidor + cArquivo + ".pdf")
		EndIf
	EndIf
	FwRestArea(aArea)
Return

Static Function fCriaPasta(cDir)
	Local lCreted := .F.

	If !ExistDir(cDir)
		MakeDir(cDir)
		lCreted := .T.
	Else
		lCreted := .T.
	EndIf
Return lCreted


/*/
	Função que retorna token de autenticação.
/*/
Static Function fToken()

	Local cToken        := ""
	Local cJson         := ""
	Local cBaseURL      := ""
	Local cPath         := ""
	Local cGrantType    := ""
	Local cUserName     := ""
	Local cPassword     := ""
	Local cResponse     := ""
	Local oRest         := Nil
	Local jResponse     := Nil
	Local aHeader       := {}

	cGrantType := GetNewPar("HP_XPASTOK","client_credentials")
	cUserName  := GetNewPar("HP_XUSETOK","23")
	cPassword  := GetNewPar("HP_XKEYTOK","wf5tZyNuzexbra9CcORorfO6YtEZAHVc8m3r1iNq")
	cBaseURL   := GetNewPar("HP_XURLTOK","https://wscore5tst.mmcb.com.br")
	cPath      := GetNewPar("HP_XPATHTK","/oauth/token")
	cJson      := "grant_type=client_credentials&client_id="+cUserName+"&client_secret="+cPassword+""

	aAdd( aHeader, 'Content-Type: application/x-www-form-urlencoded')
	aAdd( aHeader, 'Authorization: Basic ' + Encode64( ( cUserName + ':' + cPassword ) ) )
	aAdd( aHeader, 'Cache-Control: no-cache')


	oRest := FWRest():New(cBaseURL)
	oRest:setPath(cPath)
	oRest:SetPostParams(cJson)

	If (oRest:Post(aHeader))
		cResponse := oRest:GetResult()
		jResponse := JsonObject():New()

		If (ValType(jResponse:fromJson(cResponse)) == 'U')
			cToken := jResponse['access_token']
		EndIf
	Else
		cMsg  := oRest:GetHTTPCode() + " - " +oRest:GetLastError()
	EndIf

Return cToken

/*/
	Função de impressão chamada via api.
/*/
Static Function fImpDanfe(cIp, cCamDanfe)
	Local lRet          := .F.
	Local jContent  		:= JSonObject():New()
	Local cJson         := ""
	Local cBaseURL      := ""
	Local cPath         := ""
	Local cToken        := ""
	Local oRest         := Nil
	Local aHeader       := {}
	Local cMsg        	:= ""

	cBaseURL    := GetNewPar("HP_180OK","https://wscore5tst.mmcb.com.br")
	cPath       := GetNewPar("HP_180URL","/api/impressao/nf/por-ip")
	cToken      := fToken()

	aAdd( aHeader, 'Content-Type: application/json')
	aAdd( aHeader, 'Authorization: Bearer ' + cToken )

	cCamDanfe 							:= StrTran(cCamDanfe, "\hpe_data\notas\", "\")
	jContent['ip']					:= cIp
	jContent['arquivo']	    := StrTran(cCamDanfe, "\", "/")
	cJson                   := jContent:ToJson()

	If !(Empty(cToken) )
		oRest := FWRest():New(cBaseURL)
		oRest:setPath(cPath)
		oRest:SetPostParams(cJson)

		If (oRest:Post(aHeader))
			cResponse := oRest:GetResult()
			jResponse := JsonObject():New()

			If (ValType(jResponse:fromJson(cResponse)) == 'U')
				cStatus := oRest:oResponseH:cStatusCode
				cMsg    := jResponse['message']

				If ( cStatus == "200" )
					lRet := .T.
				EndIf
			EndIf
		Else
			cMsg  := oRest:GetHTTPCode() + " - " +oRest:GetLastError()
		EndIf

	Else
		ConOut( "Nao foi possivel buscar o token de autenticação. Detalhes do erro: " + cMsg)
	EndIf

Return lRet

/*/
	Retorna o caminho da impressora configurada na tabela Z20.
/*/

Static Function getCamImp(cCnpj, cSerie)
	Local cImp 		:= ""
	Local cQryZ20 := ""


	cQryZ20 := "SELECT Z20_XCAMIN FROM " + RetSQLName("Z20") + " "
	cQryZ20 += "WHERE Z20_XSERIE = '" + cSerie + "' "
	cQryZ20 += "  AND Z20_XCGC = '" + cCnpj + "' "
	cQryZ20 += "  AND Z20_FILIAL = '" + xFilial("Z20") + "' "
	cQryZ20 += "  AND D_E_L_E_T_ <> '*' "

	TCQuery cQryZ20 New Alias "QRY_Z20"
	If !QRY_Z20->(EOF())
		cImp := AllTrim(QRY_Z20->Z20_XCAMIN)
	EndIf
	QRY_Z20->(DbCloseArea())
Return cImp

/*/
	Função que irá apagar arquivo protheus data
/*/
Static Function fApagaDoc(cDir)
	If FERASE(cDir) == -1
		ConOut("Erro ao apagar o arquivo")
		Return
	Endif
Return

/*/
	Função que retorna o número da ordem de compra associada a nota fiscal, caso exista.
/*/
Static Function fbuscOp(cNota, cSerie)
	Local cQryP86   := ""
	Local cAliasQry := ""
	Local cOrdOP    := ""

	cQryP86 := "SELECT P86_OPCHAS, P86_OPINDS "
	cQryP86 += "FROM " + RetSQLName("P86") + " "
	cQryP86 += "WHERE D_E_L_E_T_ <> '*' "
	cQryP86 += "AND ( "
	cQryP86 += "    ( P86_NFSORI = '" + cNota + "' AND P86_SERORI = '" + cSerie + "' ) "
	cQryP86 += "    OR "
	cQryP86 += "    ( P86_NFSRET = '" + cNota + "' AND P86_SERRET = '" + cSerie + "' ) "
	cQryP86 += ") "

	TCQUERY cQryP86 NEW ALIAS ( cAliasQry := GetNextAlias() )

	DbSelectArea(cAliasQry)
	(cAliasQry)->(DbGoTop())
	If (cAliasQry)->(!Eof())
		If (cSerie == "24")
			cOrdOP := (cAliasQry)->P86_OPCHAS
		Elseif(cSerie == "3")
			cOrdOP := (cAliasQry)->P86_OPINDS
		EndIf
	EndIf
	(cAliasQry)->(DbCloseArea())

Return cOrdOP
