#Include "Protheus.ch"
#INCLUDE "TBICONN.CH"
#INCLUDE "topconn.ch"
#include "TOTVS.CH"
#include 'rwmake.ch'


/*
		PMN11793 - Baixa de BXV para etiquetas do P@A

		@author Carlos Daniel
		@since 12/03/2026
		@version 1.0

		Descrição:
		Rotina para processar a baixa de produtos.

		Parâmetros:
		aParam[1] - Código da Empresa
		aParam[2] - Código da Filial
*/

User Function PMN11793(aParam)

	Local cQuery     := ""
	Local cUM        := ""
	Local nQuant     := 0
	Local cProd      := ""
	Local cTM        := ""
	Local _aCab1     := {}
	Local _aItem     := {}
	Local _atotitem  := {}
	Local aLog       := {}
	Local nSucesso   := 0
	Local nErro      := 0
	Local cArqLog    := '\temp\PMN11793_ERROS.txt"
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
		CONOUT("PMN11793 EMPRESA " + aParam[1] + " - FILIAL " + aParam[2])
	Endif

	// APAGA ARQUIVO ANTERIOR SE EXISTIR
	If File(cArqLog)
		FErase(cArqLog)
	EndIf


	cQuery := "SELECT A.D4_FILIAL  AS FIL,    " + CRLF
	cQuery += "       A.D4_QUANT   AS QUANT,  " + CRLF
	cQuery += "       A.D4_COD     AS PRODUTO, " + CRLF
	cQuery += "       (SELECT B1.B1_UM        " + CRLF
	cQuery += "          FROM " + RetSQLName("SB1") + " B1                      " + CRLF
	cQuery += "         WHERE B1.D_E_L_E_T_ = ' '                               " + CRLF
	cQuery += "           AND B1.B1_COD     = A.D4_COD                          " + CRLF
	cQuery += "           AND ROWNUM         = 1) AS UM                         " + CRLF
	cQuery += "  FROM " + RetSQLName("SD4") + " A                               " + CRLF
	cQuery += " WHERE A.D_E_L_E_T_ = '*'                                        " + CRLF
	cQuery += "   AND A.D4_FILIAL  = '" + FWxFilial('SD4') + "'                 " + CRLF
	cQuery += "   AND A.D4_COD     = 'CWGR0615'                                 " + CRLF
	cQuery += "   AND A.D4_LOCAL   = 'A1'                                       " + CRLF
	cQuery += "   AND EXISTS (SELECT 1                                          " + CRLF
	cQuery += "                 FROM " + RetSQLName("SB1") + " B1               " + CRLF
	cQuery += "                WHERE B1.D_E_L_E_T_ = ' '                        " + CRLF
	cQuery += "                  AND B1.B1_COD     = A.D4_COD                   " + CRLF
	cQuery += "                  AND B1.B1_XBXV    = 'S')                       " + CRLF
	cQuery += "   AND A.D4_QUANT =                                              " + CRLF
	cQuery += "       (SELECT B.C2_QUANT                                        " + CRLF
	cQuery += "          FROM " + RetSQLName("SC2") + " B                       " + CRLF
	cQuery += "         WHERE B.D_E_L_E_T_ = ' '                                " + CRLF
	cQuery += "           AND B.C2_FILIAL  = A.D4_FILIAL                        " + CRLF
	cQuery += "           AND B.C2_NUM     = SUBSTR(A.D4_OP, 1, 6)              " + CRLF
	cQuery += "           AND B.C2_ITEM    = SUBSTR(A.D4_OP, 7, 2)              " + CRLF
	cQuery += "           AND B.C2_SEQUEN  = SUBSTR(A.D4_OP, 9, 3))             " + CRLF

	PLSQuery(cQuery, "QRYBXV")

	If Select("QRYBXV") <= 0
		CONOUT("ERRO ao executar query!")

		If lPrepEnv
			RESET ENVIRONMENT
		EndIf
		Return
	EndIf

	CONOUT("Query: " + cQuery)
	DBSelectArea("QRYBXV")

	QRYBXV->(DBGoTop())

	While QRYBXV->(!EOF())
		cUM     := QRYBXV->UM
		nQuant  := QRYBXV->QUANT
		cProd   := QRYBXV->PRODUTO

		// LIMPA OS ARRAYS
		_aCab1    := {}
		_aItem    := {}
		_atotitem := {}

		_aCab1 := {;
			{"D3_FILIAL"   , QRYBXV->FIL                            , NIL},;
			{"D3_ORDEM"    , " "                                    , NIL},;
			{"D3_DOC"      , NextNumero("SD3", 2, "D3_DOC", .T.)		, NIL},;
			{"D3_TM"       , '532'                                	, NIL},;
			{"D3_CC"       , "22033"                            		, NIL},;
			{"D3_EMISSAO"  , dDatabase                          		, NIL};
			}

		_aItem := {;
			{"D3_COD"      , cProd   								, NIL},;
			{"D3_UM"       , cUM     								, NIL},;
			{"D3_QUANT"    , nQuant  								, NIL},;
			{"D3_LOCAL"    , "A1"    								, NIL},;
			{"D3_LOCALIZ"  , "ESTOQUE"   						, NIL},;
			{"D3_OBSERVA"  , "BAIXA POR BXV P&A"    , NIL};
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
			FWrite(nHdl, "LOG DE ERROS - PMN11793" + CRLF)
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
