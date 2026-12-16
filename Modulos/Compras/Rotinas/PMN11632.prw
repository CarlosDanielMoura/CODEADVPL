#include "Totvs.ch"
#include "fileio.ch"
#include "TBICONN.ch"
#include "TopConn.ch"

#define CRLF  Chr(13) + Chr(10)
#define SEP60 Replicate("=", 60) + CRLF

/*/{Protheus.doc} PMN11632
Rotina que irá executar o schedule para realizar o endereçamento automatico e encerramento
da Op de Beneficiamento.
@type user function
@author Carlos Daniel
@since 13/07/2026
@version 1.0.0
@param aParam - Array de parâmetros que serão utilizados se vier via schedule.
/*/
User Function PMN11632(aParam)
	Local cCodEmp       := IIF(ValType(aParam) == "A", aParam[01], "")
	Local cCodFil       := IIF(ValType(aParam) == "A", aParam[02], "")
	Local lAmbientePrep := .F.
	Local cAlias        := ""
	Local cQuery        := ""
	Local lAprov        := .F.
	Local cMsg          := ""

	If (!Empty(cCodEmp) .AND. !Empty(cCodFil))
		PREPARE ENVIRONMENT EMPRESA cCodEmp FILIAL cCodFil
		lAmbientePrep := .T.
	EndIf

	CONOUT(SEP60)
	CONOUT("=== INICIO PMN11632 ===")
	CONOUT("[INFO] Data: " + DToC(Date()) + " Hora: " + Time())
	CONOUT(SEP60)

	cQuery := "SELECT Z51_OP      AS OP, "
	cQuery += "       Z51_COD     AS PRODUTO, "
	cQuery += "       Z51_QUANT   AS QUANTIDADE, "
	cQuery += "       Z51_DOC     AS DOC, "
	cQuery += "       Z51_SERIE   AS SERIE, "
	cQuery += "       Z51_TM      AS TM "
	cQuery += "FROM " + RetSqlName("Z51010") + " "
	cQuery += "WHERE D_E_L_E_T_ <> '*' "
	cQuery += "AND Z51_PROCES <> 'S' "

	TCQUERY cQuery NEW ALIAS (cAlias := GetNextAlias())

	If (cAlias)->(Eof())
		CONOUT("[INFO] Nenhum registro pendente de processamento.")
		(cAlias)->(DbCloseArea())
		If lAmbientePrep
			RESET ENVIRONMENT
		EndIf
		Return
	EndIf

	While !(cAlias)->(Eof())
		lAprov := .F.
		cMsg   := ""

		CONOUT(SEP60)
		CONOUT("[INFO] OP:"       + AllTrim((cAlias)->OP)       + ;
			" Produto:"        + AllTrim((cAlias)->PRODUTO)  + ;
			" Doc:"            + AllTrim((cAlias)->DOC)      + ;
			" Serie:"          + AllTrim((cAlias)->SERIE))
		CONOUT("[INFO] TM:"       + AllTrim((cAlias)->TM)       + ;
			" Quantidade:"     + cValToChar((cAlias)->QUANTIDADE))
		CONOUT("=== Executando Apontamento Simples ===")

		lAprov := fMata250(;
			(cAlias)->TM,;
			(cAlias)->PRODUTO,;
			(cAlias)->QUANTIDADE,;
			(cAlias)->OP,;
			(cAlias)->DOC,;
			(cAlias)->SERIE,;
			@cMsg;
			)

		fLogApont(;
			(cAlias)->OP,;
			(cAlias)->PRODUTO,;
			(cAlias)->DOC,;
			(cAlias)->SERIE,;
			lAprov,;
			cMsg;
			)

		(cAlias)->(DbSkip())
	EndDo

	(cAlias)->(DbCloseArea())

	CONOUT(SEP60)
	CONOUT("=== FIM PMN11632 ===")
	CONOUT(SEP60)

	If lAmbientePrep
		RESET ENVIRONMENT
	EndIf
Return


/*/{Protheus.doc} fMata250
  Execauto para apontamento de produção simples.
  @param cMsg - Retorna mensagem de log por referência.
  @return lAprov - .T. se sucesso, .F. se erro.
/*/
Static Function fMata250(cTM, cCod, cQuant, cOp, cDoc, cSerie, cMsg)
	Local aVetor        := {}
	Local nOpc          := 3
	Local nAux          := 0
	Local aLogAuto      := {}
	Local lAprov        := .F.

	Private lMsErroAuto    := .F.
	Private lMSHelpAuto    := .T.
	Private lAutoErrNoFile := .T.

	cMsg := ""

	aVetor := {;
		{"D3_OP"   , cOp    , NIL},;
		{"D3_COD"  , cCod   , NIL},;
		{"D3_QUANT", cQuant , NIL},;
		{"D3_TM"   , cTM    , NIL};
		}

	MSExecAuto({|x, y| mata250(x, y)}, aVetor, nOpc)

	If lMsErroAuto
		aLogAuto := GetAutoGRLog()
		For nAux := 1 To Len(aLogAuto)
			cMsg += aLogAuto[nAux]
		Next
		lAprov := .F.
		CONOUT("[ERRO] Falha no apontamento - OP:" + AllTrim(cOp) + " Doc:" + AllTrim(cDoc) + " Qtd:" + cValToChar(cQuant))
		CONOUT("[ERRO] Detalhe: " + cMsg)
	Else
		lAprov := .T.
		cMsg   := "Apontamento incluido com sucesso - OP:" + AllTrim(cOp) + " Doc:" + AllTrim(cDoc) + " Qtd:" + cValToChar(cQuant)
		CONOUT("[OK] " + cMsg)
	EndIf

Return lAprov


/*/{Protheus.doc} fLogApont
  Grava log formatado no campo Z51_MSGLOG, preservando conteúdo anterior.
/*/
Static Function fLogApont(cOp, cCod, cDoc, cSerie, lAprov, cMsg)
	Local cChave    := FWxFilial('Z51') + cOp + cDoc + cSerie
	Local cLogAtual := ""
	Local cNovoBloco := ""
	Local cStatus   := IIF(lAprov, "[OK]  ", "[ERRO]")

	cNovoBloco := SEP60
	cNovoBloco += "=== " + DToC(Date()) + " " + Time() + " - OP:" + AllTrim(cOp) + " ===" + CRLF
	cNovoBloco += "[INFO] Produto   : " + AllTrim(cCod)   + CRLF
	cNovoBloco += "[INFO] Documento : " + AllTrim(cDoc)   + CRLF
	cNovoBloco += "[INFO] Serie     : " + AllTrim(cSerie) + CRLF
	cNovoBloco += cStatus + " "         + AllTrim(cMsg)   + CRLF
	cNovoBloco += SEP60

	DbSelectArea("Z51")
	Z51->(DbSetOrder(1)) // Z51_FILIAL+Z51_OP+Z51_DOC+Z51_SERIE

	If Z51->(MsSeek(cChave))
		// Preserva log anterior e concatena novo bloco
		cLogAtual := AllTrim(Z51->Z51_MSGLOG)

		If !Empty(cLogAtual)
			cNovoBloco := cLogAtual + CRLF + cNovoBloco
		EndIf

		If RecLock('Z51', .F.)
			Z51->Z51_MSGLOG := cNovoBloco
			Z51->Z51_PROCES      := "S"
			Z51->(MsUnlock())
			CONOUT("[INFO] Log gravado no Z51_MSGLOG - Chave:" + AllTrim(cChave))
		Else
			CONOUT("[ERRO] Nao foi possivel bloquear o registro para log - Chave:" + AllTrim(cChave))
		EndIf
	Else
		CONOUT("[ERRO] Registro nao localizado para gravacao de log - Chave:" + AllTrim(cChave))
	EndIf

Return
