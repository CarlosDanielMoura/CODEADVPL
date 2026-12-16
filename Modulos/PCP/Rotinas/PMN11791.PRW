#Include "Protheus.ch"
#INCLUDE "TBICONN.CH"
#INCLUDE "topconn.ch"
#include "TOTVS.CH"
#include 'rwmake.ch'


/*
		PMN11791 - Baixa de BXV para produtos

		@author Carlos Daniel
		@since 12/03/2026
		@version 1.0

		Descrição:
		Rotina para processar a baixa de produtos em WIP com controle de qualidade (B1_XBXV = 'S') utilizando as Tabelas SBF010 e SB1010.
		A rotina irá gerar um arquivo de log detalhado em caso de erros durante o processamento.

		Parâmetros:
		aParam[1] - Código da Empresa
		aParam[2] - Código da Filial
*/

User Function PMN11791(aParam)

	Local cQuery     := ""
	Local cUM        := ""
	Local cOrigem    := 0
	Local nQuant     := 0
	Local cProd      := ""
	Local cTM        := ""
	Local _aCab1     := {}
	Local _aItem     := {}
	Local _atotitem  := {}
	Local aLog       := {}
	Local nSucesso   := 0
	Local nErro      := 0
	Local cArqLog    := '\temp\PMN11791_ERROS.txt"
	Local nHdl       := 0
	Local lPrepEnv   := .F.
	Local nX				 := 0
	Local aLogAuto 	 := {}
	Local cMsg 			 := ""
	Local nI         := 0




	Private lMsErroAuto     := .F.
	Private lMSHelpAuto     := .T.
	Private lAutoErrNoFile  := .T.


	If isblind()
		Prepare Environment Empresa aParam[1] Filial aParam[2] Modulo "EST"
		lPrepEnv := .T.
		CONOUT("PMN11791 EMPRESA " + aParam[1] + " - FILIAL " + aParam[2])
	Endif

	// APAGA ARQUIVO ANTERIOR SE EXISTIR
	If File(cArqLog)
		FErase(cArqLog)
	EndIf

	cQuery := " SELECT " + CRLF
	cQuery += " SBF.BF_FILIAL FIL, " + CRLF
	cQuery += " SBF.BF_PRODUTO PRODUTO, " + CRLF
	cQuery += " SBF.BF_QUANT QUANT, " + CRLF
	cQuery += " SB1.B1_UM UM, " + CRLF
	cQuery += " SB1.B1_ORIGEM ORIGEM " + CRLF
	cQuery += " FROM SBF010 SBF " + CRLF
	cQuery += " INNER JOIN SB1010 SB1 " + CRLF
	cQuery += " ON SB1.B1_COD = SBF.BF_PRODUTO " + CRLF
	cQuery += " AND SB1.B1_FILIAL = CAST(SUBSTR(SBF.BF_FILIAL,1,2) AS CHAR(2)) " + CRLF
	cQuery += " AND SB1.D_E_L_E_T_ <> '*' " + CRLF
	cQuery += " AND SB1.B1_XBXV = 'S' " + CRLF
	cQuery += " WHERE SBF.D_E_L_E_T_ <> '*' " + CRLF
	cQuery += " AND SBF.BF_LOCAL = 'D1' " + CRLF
	cQuery += " AND SBF.BF_LOCALIZ = 'WIP' " + CRLF
	cQuery += " AND SBF.BF_QUANT > 0 " + CRLF
	cQuery += " AND SBF.BF_FILIAL = '" + FWxFilial("SBF") + "' " + CRLF
	cQuery += " ORDER BY " + CRLF
	cQuery += " SBF.BF_PRODUTO, " + CRLF
	cQuery += " SBF.BF_LOCALIZ, " + CRLF
	cQuery += " SB1.B1_UM, " + CRLF
	cQuery += " SB1.B1_ORIGEM "

	PLSQuery(cQuery, "QRYBXV")

	If Select("QRYBXV") <= 0
		CONOUT("ERRO ao executar query!")
		If lPrepEnv
			RESET ENVIRONMENT
		EndIf
		Return
	EndIf

	DBSelectArea("QRYBXV")
	QRYBXV->(DBGoTop())

	While QRYBXV->(!EOF())
		cUM     := QRYBXV->UM
		nQuant  := QRYBXV->QUANT
		cOrigem := QRYBXV->ORIGEM
		cProd   := QRYBXV->PRODUTO

		If (cOrigem $ '0|3|4|5|8')
			cTM := '532'
		Else
			cTM := '531'
		EndIf

		// LIMPA OS ARRAYS
		_aCab1    := {}
		_aItem    := {}
		_atotitem := {}

		_aCab1 := {;
			{"D3_FILIAL"   , QRYBXV->FIL                            , NIL},;
			{"D3_ORDEM"    , " "                                    , NIL},;
			{"D3_DOC"      , NextNumero("SD3", 2, "D3_DOC", .T.)		, NIL},;
			{"D3_TM"       , cTM                                		, NIL},;
			{"D3_CC"       , "10036"                            		, NIL},;
			{"D3_EMISSAO"  , dDatabase                          		, NIL};
			}

		_aItem := {;
			{"D3_COD"      , cProd   						, NIL},;
			{"D3_UM"       , cUM     						, NIL},;
			{"D3_QUANT"    , nQuant  						, NIL},;
			{"D3_LOCAL"    , "D1"    						, NIL},;
			{"D3_LOCALIZ"  , "WIP"   						, NIL},;
			{"D3_OBSERVA"  , "BAIXA POR BXV"    , NIL};
			}

		//D3_OBSERVA

		aAdd(_atotitem, _aItem)

		lMsErroAuto := .F.

		MSExecAuto({|x, y, z| MATA241(x, y, z)}, _aCab1, _atotitem, 3)

		If lMsErroAuto

			aLogAuto := GetAutoGRLog()
			For nI := 1 To Len(aLogAuto)
				cMsg += aLogAuto[nI]
			Next

			nErro++
			aAdd(aLog, "Produto: " + cProd)
			aAdd(aLog, "Quantidade: " + cValToChar(nQuant))
			aAdd(aLog, "TM: " + cTM)
			aAdd(aLog, "Erro: " + cMsg)
			aAdd(aLog, Replicate("-", 80))

			CONOUT("ERRO ao processar produto: " + cProd)
		Else
			nSucesso++
			CONOUT("Sucesso ao processar produto: " + cProd)
		EndIf

		QRYBXV->(DBSkip())
	EndDo

	If Select("QRYBXV") > 0
		QRYBXV->(DbCloseArea())
	EndIf

	// GERA ARQUIVO DE LOG APENAS SE HOUVER ERROS
	If nErro > 0
		nHdl := FCreate(cArqLog)

		If nHdl > 0
			FWrite(nHdl, "==========================================" + CRLF)
			FWrite(nHdl, "LOG DE ERROS - PMN11791" + CRLF)
			FWrite(nHdl, "Data/Hora: " + DTOC(Date()) + " " + Time() + CRLF)
			FWrite(nHdl, "Empresa/Filial: " + aParam[1] + "/" + aParam[2] + CRLF)
			FWrite(nHdl, "==========================================" + CRLF)
			FWrite(nHdl, CRLF)
			FWrite(nHdl, "Total Processados: " + cValToChar(nSucesso + nErro) + CRLF)
			FWrite(nHdl, "Sucesso: " + cValToChar(nSucesso) + CRLF)
			FWrite(nHdl, "Erros: " + cValToChar(nErro) + CRLF)
			FWrite(nHdl, CRLF)
			FWrite(nHdl, "==========================================" + CRLF)
			FWrite(nHdl, "DETALHAMENTO DOS ERROS:" + CRLF)
			FWrite(nHdl, "==========================================" + CRLF)
			FWrite(nHdl, CRLF)

			For nX := 1 To Len(aLog)
				FWrite(nHdl, aLog[nX] + CRLF)
			Next nX

			FClose(nHdl)

			CONOUT("Log de erros gerado em: " + cArqLog)
		Else
			CONOUT("ERRO ao criar arquivo de log: " + cArqLog)
		EndIf
	Else
		CONOUT("Processamento concluido sem erros!")
	EndIf

	If lPrepEnv
		RESET ENVIRONMENT
	EndIf

Return
