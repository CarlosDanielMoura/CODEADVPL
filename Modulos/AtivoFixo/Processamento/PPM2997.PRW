#Include "totvs.ch"
#Include "TopConn.ch"


/*


*/

/*/{Protheus.doc} PMN2997
  Arquivo que irá processar e importar o arquivo CSV de DATA DE BLOQUEIO NA SN1
@type user function
@author Carlos Daniel
@since 18/08/2025
@version 1.0.0
/*/


/*
Modelo do arquivo CSV (separador ponto e vírgula):
	N1_FILIAL;N1_CBASE;N1_ITEM;N1_DTBLOQ
	01020011;0000103505;0001;18/08/2025
*/

User Function PMN2997()
	LerArq()
Return



Static Function LerArq()
	Local aArea     := GetArea()
	Private cArqOri := ""

	cArqOri := tFileDialog("CSV files (*.csv) ", 'Seleção de Arquivos', , , .F., )
	If ! Empty(cArqOri)
		If File(cArqOri) .And. Upper(SubStr(cArqOri, RAt('.', cArqOri) + 1, 3)) == 'CSV'
			Processa({|| fImporta() }, "Importando...")
		Else
			MsgStop("Arquivo e/ou extensão inválida!", "Atenção")
		EndIf
	EndIf

	RestArea(aArea)
Return


Static Function fImporta()
	Local aArea         := GetArea()
	Local cArqLog       := "zImpSN1_" + dToS(Date()) + "_" + StrTran(Time(), ':', '-') + ".txt"
	Local nTotLinhas    := 0
	Local cLinAtu       := ""
	Local cValid        := ""
	Local nLinhaAtu     := 0
	Local aLinha        := {}
	Local oArquivo
	Local aLinhas
	Local aDados        := {}
	Local nProcessados  := 0
	Local nErros        := 0
	Private cDirLog     := "C:\logs_importacao\"
	Private cLog        := ""

	If !ExistDir(cDirLog)
		MakeDir(cDirLog)
	EndIf

	cLog += "==== INÍCIO DA ATUALIZAÇÃO SN1 ====" + CRLF
	cLog += "Arquivo: " + cArqOri + CRLF
	cLog += "Data/Hora: " + DToC(Date()) + " " + Time() + CRLF
	cLog += "REGRA: N1_DTBLOQ só pode ser alterado se N1_BAIXA estiver vazio" + CRLF
	cLog += "FUNCIONALIDADE: Permite BLOQUEAR (com data) ou DESBLOQUEAR (sem data)" + CRLF + CRLF

	oArquivo := FWFileReader():New(cArqOri)

	If (oArquivo:Open())
		If !(oArquivo:Eof())
			aLinhas     := oArquivo:GetAllLines()
			nTotLinhas  := Len(aLinhas)
			ProcRegua(nTotLinhas)
			oArquivo  := FWFileReader():New(cArqOri)
			oArquivo:Open()
			while (oArquivo:HasLine())
				cLinAtu := oArquivo:GetLine()
				aLinha := TrataLinhaCSV(cLinAtu, ";")
				If nLinhaAtu == 0
					AAdd(aDados, aLinha)
					cLog += "Cabeçalho lido: " + cLinAtu + CRLF
					cLog += "Total de campos no cabeçalho: " + cValToChar(Len(aLinha)) + CRLF

					cValid := ValidSN1(aLinha)
					cLog += cValid
					If !Empty(cValid)
						cLog += "Importação interrompida devido a campos inválidos no cabeçalho." + CRLF
						MemoWrite(cDirLog + cArqLog, cLog)
						MsgStop("Importação interrompida! Verifique o log para detalhes.", "Erro de Cabeçalho")
						RestArea(aArea)
						Return
					EndIf
				Else
					// Processa linha de dados
					If ProcessaLinhaSN1(aLinha, aDados[1], nLinhaAtu)
						nProcessados++
					Else
						nErros++
					EndIf
				EndIf
				nLinhaAtu++
				IncProc("Processando linha " + cValToChar(nLinhaAtu) + " de " + cValToChar(nTotLinhas) + "...")
			EndDo

			cLog += CRLF + "==== RESUMO DA ATUALIZAÇÃO ====" + CRLF
			cLog += "Total de linhas processadas: " + cValToChar(nLinhaAtu-1) + CRLF
			cLog += "Registros atualizados: " + cValToChar(nProcessados) + CRLF
			cLog += "Erros/Negados: " + cValToChar(nErros) + CRLF

			MemoWrite(cDirLog + cArqLog, cLog)

			MsgInfo("Atualização concluída!" + CRLF + ;
				"Processados: " + cValToChar(nProcessados) + CRLF + ;
				"Erros: " + cValToChar(nErros) + CRLF +;
				"Verifique o arquivo de log em " + cDirLog + cArqLog, "Resultado: ")
		Else
			MsgStop("Arquivo não tem conteúdo!", "Atenção")
			cLog += "Arquivo não tem conteúdo!" + CRLF
			MemoWrite(cDirLog + cArqLog, cLog)
		EndIf
	EndIf
	oArquivo:Close()
	RestArea(aArea)
Return

Static Function ProcessaLinhaSN1(aLinha, aCabecalho, nLinha)
	Local lRet          := .T.
	Local cFilialN1     := ""
	Local cCBase        := ""
	Local cItem         := ""
	Local dDtBloq       := CToD("")
	Local cDataTexto    := ""
	Local lDesbloqueio  := .F.
	Local nPosFilial    := aScan(aCabecalho, "N1_FILIAL")
	Local nPosCBase     := aScan(aCabecalho, "N1_CBASE")
	Local nPosItem      := aScan(aCabecalho, "N1_ITEM")
	Local nPosDtBloq    := aScan(aCabecalho, "N1_DTBLOQ")

	// Valida se os campos obrigatórios estão no cabeçalho
	If nPosFilial == 0 .Or. nPosCBase == 0 .Or. nPosItem == 0 .Or. nPosDtBloq == 0
		cLog += "Linha " + cValToChar(nLinha) + ": Campos obrigatórios não encontrados no cabeçalho" + CRLF
		Return .F.
	EndIf

	// Mapeia os dados
	If nPosFilial <= Len(aLinha)
		cFilialN1   := PadR(AllTrim(aLinha[nPosFilial]), TamSX3("N1_FILIAL")[1])
	EndIf
	If nPosCBase <= Len(aLinha)
		cCBase      := PadR(AllTrim(aLinha[nPosCBase]), TamSX3("N1_CBASE")[1])
	EndIf
	If nPosItem <= Len(aLinha)
		cItem       := PadR(AllTrim(aLinha[nPosItem]), TamSX3("N1_ITEM")[1])
	EndIf
	If nPosDtBloq <= Len(aLinha)
		cDataTexto  := AllTrim(aLinha[nPosDtBloq])

		// Se o campo está vazio, é um desbloqueio
		If Empty(cDataTexto)
			lDesbloqueio 	:= .T.
			dDtBloq 			:= CToD("") // Data vazia para desbloqueio
		Else
			dDtBloq 			:= ValidaData(cDataTexto)
			lDesbloqueio 	:= .F.
		EndIf
	EndIf

	// Valida dados obrigatórios
	If Empty(cFilialN1) .Or. Empty(cCBase) .Or. Empty(cItem)
		cLog += "Linha " + cValToChar(nLinha) + ": Dados obrigatórios não informados (Filial/Base/Item)" + CRLF
		Return .F.
	EndIf

	// Valida data de bloqueio (apenas se não for desbloqueio)
	If !lDesbloqueio .And. Empty(dDtBloq) .And. !Empty(cDataTexto)
		cLog += "Linha " + cValToChar(nLinha) + ": Data inválida '" + cDataTexto + "' - " + AllTrim(cCBase) + "/" + AllTrim(cItem) + CRLF
		Return .F.
	EndIf

	// Busca o registro na SN1
	DbSelectArea("SN1")
	SN1->(DbSetOrder(1)) // N1_FILIAL+N1_CBASE+N1_ITEM

	If SN1->(DbSeek(cFilialN1 + cCBase + cItem))
		// REGRA PRINCIPAL: Verifica se N1_BAIXA está vazio
		If !Empty(SN1->N1_BAIXA)
			cLog += "Linha " + cValToChar(nLinha) + ": OPERAÇÃO NEGADA - Ativo baixado em " + DToC(SN1->N1_BAIXA) + " - " + AllTrim(cCBase) + "/" + AllTrim(cItem) + CRLF
			Return .F.
		EndIf

		// Atualiza N1_DTBLOQ
		RecLock("SN1", .F.)
		SN1->N1_DTBLOQ := dDtBloq
		SN1->(MsUnlock())

		// Log diferenciado para bloqueio e desbloqueio
		If lDesbloqueio
			cLog += "Linha " + cValToChar(nLinha) + ": SUCESSO - DESBLOQUEIO realizado - " + AllTrim(cCBase) + "/" + AllTrim(cItem) + CRLF
		Else
			cLog += "Linha " + cValToChar(nLinha) + ": SUCESSO - BLOQUEIO atualizado para " + DToC(dDtBloq) + " - " + AllTrim(cCBase) + "/" + AllTrim(cItem) + CRLF
		EndIf
	Else
		cLog += "Linha " + cValToChar(nLinha) + ": ERRO - Registro não encontrado - " + AllTrim(cCBase) + "/" + AllTrim(cItem) + CRLF
		lRet := .F.
	EndIf

Return lRet

Static Function ValidaData(cData)
	Local dDataRet := CToD("")
	Local aFormatos := {"DD/MM/YYYY", "DD/MM/YY", "YYYY-MM-DD", "DD-MM-YYYY"}
	Local i := 0
	Local cDataLimpa := ""

	// Remove espaços  desnecessários
	cDataLimpa := AllTrim(cData)

	// Se está vazio, retorna data vazia
	If Empty(cDataLimpa)
		Return dDataRet
	EndIf

	// Tenta converter com CToD primeiro (formato padrão DD/MM/YYYY)
	dDataRet := CToD(cDataLimpa)

	// Se conseguiu converter e a data é válida
	If !Empty(dDataRet) .And. Year(dDataRet) >= 1900 .And. Year(dDataRet) <= 2100
		Return dDataRet
	EndIf

	// Tenta outros formatos se o padrão não funcionou
	For i := 1 To Len(aFormatos)
		dDataRet := TentaConverterData(cDataLimpa, aFormatos[i])
		If !Empty(dDataRet)
			Return dDataRet
		EndIf
	Next i

	// Se chegou até aqui, a data é inválida
Return CToD("")

Static Function TentaConverterData(cData, cFormato)
	Local dDataRet        := CToD("")
	Local cDia            := ""
	Local cMes            := ""
	Local cAno            := ""
	Local cDataFormatada  := ""

	// Remove todos os separadores
	cData := StrTran(cData, "/", "")
	cData := StrTran(cData, "-", "")
	cData := StrTran(cData, ".", "")

	// Valida se tem apenas números e tamanho adequado (agora só 8)
	If !IsDigit(cData) .Or. Len(cData) != 8
		Return CToD("")
	EndIf

	Do Case
	Case cFormato == "DD/MM/YYYY"
		cDia := SubStr(cData, 1, 2)
		cMes := SubStr(cData, 3, 2)
		cAno := SubStr(cData, 5, 4)
	Case cFormato == "YYYY-MM-DD"
		cAno := SubStr(cData, 1, 4)
		cMes := SubStr(cData, 5, 2)
		cDia := SubStr(cData, 7, 2)
	Case cFormato == "DD-MM-YYYY"
		cDia := SubStr(cData, 1, 2)
		cMes := SubStr(cData, 3, 2)
		cAno := SubStr(cData, 5, 4)
	EndCase

	// Valida ranges básicos e tamanho fixo do mês
	If Len(cMes) != 2 .Or. ;
			Val(cDia)  < 1     .Or. Val(cDia) > 31 .Or. ;
			Val(cMes) < 1     .Or. Val(cMes) > 12 .Or. ;
			Val(cAno) < 1900  .Or. Val(cAno) > 2100
		Return CToD("")
	EndIf

	// Monta data no formato DD/MM/AAAA para CToD
	cDataFormatada  := cDia + "/" + cMes + "/" + cAno
	dDataRet        := CToD(cDataFormatada)

Return dDataRet


Static Function TrataLinhaCSV(cLinha, cSeparador)
	Local aRet      := {}
	Local nPos      := 1
	Local nProxPos  := 0
	Local cCampo    := ""

	// Garante que a linha termine com o separador para pegar o último campo vazio
	If Right(cLinha, 1) != cSeparador
		cLinha += cSeparador
	EndIf

	While nPos <= Len(cLinha)
		nProxPos := At(cSeparador, SubStr(cLinha, nPos))

		If nProxPos > 0
			cCampo := SubStr(cLinha, nPos, nProxPos - 1)
			AAdd(aRet, AllTrim(cCampo))
			nPos += nProxPos
		Else
			Exit
		EndIf
	EndDo
Return aRet

Static Function ValidSN1(aCampoCab)
	Local nAtual  := 1
	Local cLogVal := ""

	FOR nAtual := 1 to Len(aCampoCab)
		DbSelectArea("SN1")
		If FieldPos(aCampoCab[nAtual]) == 0
			cLogVal += "Campo '" + aCampoCab[nAtual] + "' não encontrado na estrutura SN1." + CRLF
		EndIf
	NEXT
Return cLogVal


