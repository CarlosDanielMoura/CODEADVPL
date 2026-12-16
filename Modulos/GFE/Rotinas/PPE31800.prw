#include "totvs.ch"
#include "protheus.ch"
#include "fileio.ch"
#include "topconn.ch"

/**
 * User Function PPE31800
 *
 * Adiciona um novo item à nota fiscal antes da integração com o módulo fiscal documento de entrada.
 *
 * @author Carlos Daniel de Moura Santos
 * @since 16/05/2025
 * @version 1.0.2
 *
 */

User Function PPE31800()

	//Variaveis de Array
	Local aDocFrete 	 := ParamIXB[1]
	Local aItemDoc  	 := ParamIXB[2]
	Local aRet      	 := {}
	Local aNovoItem 	 := {}
	Local aCentroPorNota := {}
	Local aConta		 := {}

	//Variveis de Controle de Texto
	Local cNrdf       := space(TamSx3("GW3_NRDF")[1])
	Local cSerdf      := space(TamSx3("GW3_SERDF")[1])
	Local cQryGW4     := ""
	Local cQrySD2     := ""
	Local cQryTotal   := ""
	Local cNrDc       := ""
	Local cSerieDc    := ""
	Local cProxItem   := ""
	Local cEspecie 	  := M->GW3_CDESP
	Local cOrigemProd := ""

	//Variveis de Controle Numericas
	Local nProx            := Len(aItemDoc)
	Local nVlrFrete 	   := GW3_VLDF
	Local nTotalGeralItens := 0
	Local nVlrRateio 	   := 0
	Local nCountItens 	   := 0
	Local nTotal		   := 0
	Local cAplica          := ""

	// Contadores do Loop
	Local i           := 0
	Local aRatCC      := {}   // { cChave, nValorRateado }
	Local nPos        := 0
	Local nVlrItem    := 0
	Local nVlrDistrib := 0    // soma do que já foi distribuído, já arredondado
	Local nDif        := 0
	Local nUltItem    := 0    // posição em aItemDoc do último item de frete criado
	Local nPosVal     := 0
	Local cChave      := ""
	Local cEmisDf     := ""   // emissor (transportadora) do documento de frete





	If (!Empty(ADOCFRETE[1][2]))
		cNrdf := ADOCFRETE[1][2]
		cSerdf 	:= ADOCFRETE[2][2]
		cEmisDf := GW3->GW3_EMISDF
		aDel(aItemDoc, 1)
		aSize(aItemDoc, Len(aItemDoc) - 1)

		//Buscando itens da nota fiscal para rateio do frete

		cQryTotal := "SELECT SUM(D2_TOTAL) AS TOTAL_ITENS FROM " + RetSQLName("SD2") + " SD2 " + ;
			"WHERE D_E_L_E_T_ = ' ' " + ;
			"AND D2_FILIAL = '" + FWxFilial('SD2') + "' " + ;
			"AND EXISTS (SELECT 1 FROM " + RetSQLName("GW4") + " GW4 " + ;
			"WHERE GW4.D_E_L_E_T_ = ' ' " + ;
			"AND GW4.GW4_FILIAL = '" + FWxFilial('GW4') + "' " + ;
			"AND GW4.GW4_EMISDF = '" + cEmisDf + "' " + ;
			"AND GW4.GW4_CDESP = '" + cEspecie + "' " + ;
			"AND GW4.GW4_NRDF = '" + cNrdf + "' " + ;
			"AND GW4.GW4_SERDF = '" + cSerdf + "' " + ;
			"AND GW4.GW4_NRDC = SD2.D2_DOC AND GW4.GW4_SERDC = SD2.D2_SERIE)"


		TCQuery cQryTotal New Alias "QRY_TOTGERAL"

		If !QRY_TOTGERAL->(EOF())
			nTotalGeralItens := QRY_TOTGERAL->TOTAL_ITENS
		EndIf
		QRY_TOTGERAL->(DbCloseArea())


		//Buscando documentos vinculados ao documento de frete

		cQryGW4 := "SELECT * FROM " + RetSQLName("GW4") + " " + ;
			"WHERE D_E_L_E_T_ = ' ' " + ;
			"AND GW4_FILIAL = '" + FWxFilial('GW4') + "' " + ;
			"AND GW4_EMISDF = '" + cEmisDf + "' " + ;
			"AND GW4_CDESP = '" + cEspecie + "' " + ;
			"AND GW4_NRDF = '" + cNrdf + "' " + ;
			"AND GW4_SERDF = '" + cSerdf + "'"


		TCQuery cQryGW4 New Alias "QRY_GW4"


		While !QRY_GW4->(EoF())
			cNrDc   		 	:= QRY_GW4->GW4_NRDC
			cSerieDc 		 	:= QRY_GW4->GW4_SERDC
			nTotal   			:= 0
			nVlrRateio 		:= 0
			//nVlrSumRateio := 0


			cQrySD2 := "SELECT * FROM " + RetSQLName("SD2") + " " + ;
				"WHERE D_E_L_E_T_ = ' ' " + ;
				"AND D2_FILIAL = '" + FWxFilial('SD2') + "' " + ;
				"AND D2_DOC = '" + cNrDc + "' " + ;
				"AND D2_SERIE = '" + cSerieDc + "'"

			TCQuery cQrySD2 New Alias "QRY_SD2"

			nCountItens := 0
			aRatCC      := {}

			While !QRY_SD2->(EoF())
				nCountItens++

				If nTotalGeralItens > 0
					nVlrRateio := (QRY_SD2->D2_TOTAL / nTotalGeralItens) * nVlrFrete
				Else
					nVlrRateio := 0
				EndIf

				cChave := AllTrim(cNrDc) + "|" + AllTrim(cSerieDc) + "|" + ;
				          AllTrim(QRY_SD2->D2_CCUSTO) + "|" + AllTrim(QRY_SD2->D2_CF)

				nPos := AScan(aRatCC, {|x| x[1] == cChave })
				If nPos == 0
					AAdd(aRatCC, { cChave, nVlrRateio })
				Else
					aRatCC[nPos][2] += nVlrRateio
				EndIf

				QRY_SD2->(DbSkip())
			EndDo

			/*While !QRY_SD2->(EoF())
				nCountItens++
				nTotal := nTotal +  QRY_SD2->D2_TOTAL



				If nTotalGeralItens > 0
					nVlrRateio     := (QRY_SD2->D2_TOTAL / nTotalGeralItens) * nVlrFrete
					nVlrSumRateio  := nVlrSumRateio + nVlrRateio
				Else
					nVlrRateio := 0
				EndIf
				QRY_SD2->(DbSkip())
			EndDo */

			QRY_SD2->(DbGoTop())

			for i := 1 to nCountItens

				cChave := AllTrim(cNrDc) + "|" + AllTrim(cSerieDc) + "|" + AllTrim(QRY_SD2->D2_CCUSTO) + "|" + AllTrim(QRY_SD2->D2_CF)

				if AScan(aCentroPorNota, {|x| x == cChave }) == 0
					AAdd(aCentroPorNota, cChave)

					cProxItem := StrZero(nProx, 4)


					DbSelectArea("SB1")
					SB1->(DbSetOrder(1))
					If SB1->(MsSeek(FWxFilial('SB1') + QRY_SD2->D2_COD))
						cOrigemProd					:= SB1->B1_ORIGEM
						cAplica 						:= SB1->B1_XAPLICA
					EndIf
					SB1->(DbCloseArea())

					// Definindo a conta contábil do Produto de frete
					aConta := RegraCTB(QRY_SD2->D2_LOCAL, QRY_SD2->D2_CF,QRY_SD2->D2_CLIENTE,QRY_SD2->D2_LOJA,QRY_SD2->D2_DOC,QRY_SD2->D2_SERIE,cEspecie, QRY_SD2->D2_CCUSTO, QRY_SD2->D2_TP, cOrigemProd,cAplica)


					if (  Empty(aConta[1]) .OR. Empty(aConta[2]) .OR. Empty(aConta[3])  )
						TxtLog("CTe BLOQUEADO - Regra invalida, pois não retornou conta contábil, Tipo de Operação e Produto para o item de frete do documento: " + cNrDc + " - Serie: " + cSerieDc + " - Centro de Custo: " + QRY_SD2->D2_CCUSTO + " - CFOP: " + QRY_SD2->D2_CF + " - Armazém: " + QRY_SD2->D2_LOCAL + " - Tipo Produto: " + QRY_SD2->D2_TP + " - Origem Produto: " + cOrigemProd)
						Help( ,, 'HELP',, "O Documento de Frete não pode ser integrado, pois não a regras suficiente" + ;
							"É necessário olhar os log gerado C:\temp\GFE\saida\regras_cte", 1, 0)
					Endif

					IF (cEspecie == "NFST")
						aDocFrete[11][2] := "NFS"
					Else
						aDocFrete[11][2] := "CTE"
					EndIf

					nPos     := AScan(aRatCC, {|x| x[1] == cChave })
					nVlrItem := IIf(nPos > 0, Round(aRatCC[nPos][2], 2), 0)
					nVlrDistrib += nVlrItem

						//{"D1_VUNIT"   , nVlrSumRateio                       					, Nil},;
						//{"D1_TOTAL"   ,	nVlrSumRateio                         				, Nil},;
					aNovoItem := {;
						{"D1_ITEM"    , cProxItem                                 		, Nil},;
						{"D1_DOC"     , PadR(ADOCFRETE[1][2], TamSx3("D1_DOC")[1])		, Nil},;
						{"D1_SERIE"   , QRY_SD2->D2_SERIE                         		, Nil},;
						{"D1_FORNECE" , ADOCFRETE[3][2]                           		, Nil},;
						{"D1_LOJA"    , ADOCFRETE[4][2]                           		, Nil},;
						{"D1_EMISAO"  , ADOCFRETE[5][2]                           		, Nil},;
						{"D1_COD"     , aConta[2]                                 		, Nil},;
						{"D1_UM"      , QRY_SD2->D2_UM                            		, Nil},;
						{"D1_QUANT"   , 1                         		                , Nil},;
						{"D1_VUNIT"   , nVlrItem                                  		, Nil},;
						{"D1_TOTAL"   , nVlrItem                                  		, Nil},;
						{"D1_CONTA"   , aConta[1]                      					, Nil},;
						{"D1_ITEMCTA" , QRY_SD2->D2_ITEMCC                        		, Nil},;
						{"D1_CC"      , QRY_SD2->D2_CCUSTO                        		, Nil},;
						{"D1_VALICM"  , QRY_SD2->D2_VALICM                        		, Nil},;
						{"D1_PICM"    , QRY_SD2->D2_PICM                          		, Nil},;
						{"D1_BASEICM" , QRY_SD2->D2_BASEICM                       		, Nil},;
						{"D1_ICMSET"  , 0                         										, Nil},;
						{"D1_OPER"		, aConta[3]																			, Nil};
						}
					//{"D1_VALFRE"  , nVlrSumRateio                              		, Nil};
						AAdd(aItemDoc, aNovoItem)
						nUltItem := Len(aItemDoc)
					nProx++
				endif
				QRY_SD2->(DbSkip())
			next

			QRY_SD2->(DbCloseArea())

			QRY_GW4->(DbSkip())
		EndDo
		QRY_GW4->(DbCloseArea())

		// Ajuste de arredondamento: diferença vai para o último item de frete
		nDif := Round(nVlrFrete - nVlrDistrib, 2)
		If nUltItem > 0 .And. nDif <> 0 .And. nVlrDistrib > 0
			nPosVal := AScan(aItemDoc[nUltItem], {|x| x[1] == "D1_VUNIT" })
			If nPosVal > 0
				aItemDoc[nUltItem][nPosVal][2] += nDif
			EndIf
			nPosVal := AScan(aItemDoc[nUltItem], {|x| x[1] == "D1_TOTAL" })
			If nPosVal > 0
				aItemDoc[nUltItem][nPosVal][2] += nDif
			EndIf
		EndIf
	EndIf

	AAdd(aRet, {aDocFrete, aItemDoc})
Return aRet



Static Function RegraCTB(cArmz, cCFOP, cCliente, cLoja, cDocumento, cSerie, cEspecie,	cCentroCusto,cTipoProd, cOrigemProd, cAplica)
	Local cProdCod 	:= ""
	Local cConta   	:= ""
	Local cChaveZ19 := Alltrim(cCFOP) + "|" + Alltrim(Left(cCentroCusto,1)) + "|" + Alltrim(cArmz)  + "|" + Alltrim(cTipoProd)
	Local cTpOper   := ""
	Local cValArm 	:= "|" + AllTrim(SuperGetMV("HP_ARMA318", .F., "C5|C1|B1|B3|A1|A2|E1|D1|R2|97")) + "|"



	aDados := StrTokArr(cChaveZ19, '|')
	cQueryZ19 := ""
	cQueryZ19 := "SELECT " + CRLF
	cQueryZ19 += " Z19_FILIAL	," + CRLF
	cQueryZ19 += " Z19_COD		," + CRLF
	cQueryZ19 += " Z19_CODPRO	," + CRLF
	cQueryZ19 += " Z19_CONTA	," + CRLF
	cQueryZ19 += " Z19_EXPRES	," + CRLF
	cQueryZ19 += " Z19_TIPO		," + CRLF
	cQueryZ19 += " Z19_ARMA		," + CRLF
	cQueryZ19 += " Z19_ORICC	," + CRLF
	cQueryZ19 += " Z19_TPOPER	," + CRLF
	cQueryZ19 += " Z19_ESPECI	," + CRLF
	cQueryZ19 += " utl_raw.cast_to_varchar2(dbms_lob.substr(Z19_CFOPS, 32767, 1)) AS Z19_CFOPS_TXT " + CRLF
	cQueryZ19 += "FROM Z19010 " + CRLF
	cQueryZ19 += "WHERE utl_raw.cast_to_varchar2(dbms_lob.substr(Z19_CFOPS, 32767, 1)) LIKE '%" + AllTrim(aDados[1]) + "%' " + CRLF
	cQueryZ19 += " AND Z19_ESPECI = '" + AllTrim(cEspecie) + "' " + CRLF
	cQueryZ19 += " AND D_E_L_E_T_ <> '*'"


	If (AllTrim(cTipoProd) != "AI")
		cQueryZ19 += " AND Z19_TIPO <> 'AI'"+ CRLF
	ElseIf AllTrim(cTipoProd) == "AI" .AND. (Alltrim(cAplica) == "98")
		cQueryZ19 += " AND Z19_TIPO = '" + AllTrim(cTipoProd) + "' " + CRLF
		cQueryZ19 += " AND Z19_APLICA = '" + AllTrim(cAplica) + "' " + CRLF
	Else
		cQueryZ19 += " AND Z19_TIPO = '" + AllTrim(cTipoProd) + "' " + CRLF
	EndIF

	// Do Case
	// Case ((Alltrim(cArmz) == "C5") .OR. (Alltrim(cArmz) == "C1"))
	// 	cQueryZ19 += " AND Z19_ARMA = '" + AllTrim(cArmz) + "' " + CRLF
	// Case ((Alltrim(cArmz) == "B1") .OR. (Alltrim(cArmz) == "B3"))
	// 	cQueryZ19 += " AND Z19_ARMA = '" + AllTrim(cArmz) + "' " + CRLF
	// Case ((Alltrim(cArmz) == "A1"))
	// 	cQueryZ19 += " AND Z19_ARMA = '" + AllTrim(cArmz) + "' " + CRLF
	// Case ((Alltrim(cArmz) == "A2"))
	// 	cQueryZ19 += " AND Z19_ARMA = '" + AllTrim(cArmz) + "' " + CRLF
	// Case ((Alltrim(cArmz) == "E1"))
	// 	cQueryZ19 += " AND Z19_ARMA = '" + AllTrim(cArmz) + "' " + CRLF
	// Case ((Alltrim(cArmz) == "D1"))
	// 	cQueryZ19 += " AND Z19_ARMA = '" + AllTrim(cArmz) + "' " + CRLF
	// Case ((Alltrim(cArmz) == "R2"))
	// 	cQueryZ19 += " AND Z19_ARMA = '" + AllTrim(cArmz) + "' " + CRLF
	// Otherwise
	// 	cQueryZ19 += " AND Z19_ARMA = ' ' " + CRLF
	// EndCase

	If "|" + Alltrim(cArmz) + "|" $ cValArm
		cQueryZ19 += " AND Z19_ARMA = '" + AllTrim(cArmz) + "' " + CRLF
	Else
		cQueryZ19 += " AND Z19_ARMA = ' ' " + CRLF
	EndIf


	Do Case
	Case (AllTrim(cOrigemProd) == "0") .OR. (AllTrim(cOrigemProd) == "3")  .OR. (AllTrim(cOrigemProd) == "4") .OR. (AllTrim(cOrigemProd) == "5") .OR. (AllTrim(cOrigemProd) == "8")   // 0, 3,4,5,8 - Nacional Z19_EXPRES
		cQueryZ19 += " AND Z19_EXPRES = 'N' " + CRLF
	Case (AllTrim(cOrigemProd) == "1")  .OR. (AllTrim(cOrigemProd) == "2")  .OR. (AllTrim(cOrigemProd) == "6") .OR. (AllTrim(cOrigemProd) == "7")  // 1,2,6,7 - Importado Z19_EXPRES
		cQueryZ19 += " AND Z19_EXPRES = 'I' " + CRLF
	EndCase

	TCQuery cQueryZ19 New Alias "QRY_Z19"

	While !QRY_Z19->(EoF())
		cProdCod := QRY_Z19->Z19_CODPRO
		cConta   := QRY_Z19->Z19_CONTA
		cTpOper  := QRY_Z19->Z19_TPOPER
		QRY_Z19->(DbSkip())
	EndDo

	QRY_Z19->(DbCloseArea())

Return {cConta, cProdCod, cTpOper}


Static Function TxtLog(cMsg)
	Local cArquivo := "C:\temp\GFE\saida\regras_cte.txt" // caminho do log
	Local nHandle  := 0
	Local cLinha   := ""

	cLinha := DToC(Date()) + " " + Time() + " - " + cMsg + CRLF

	If File(cArquivo)
		nHandle := FOpen(cArquivo, FO_WRITE)
		FSeek(nHandle, 0, FS_END)
	Else
		nHandle := FCreate(cArquivo)
	EndIf

	If nHandle < 0
		ConOut("Erro ao criar log: " + Str(FError()))
	Else
		FWrite(nHandle, cLinha)
		FClose(nHandle)
	EndIf
Return
