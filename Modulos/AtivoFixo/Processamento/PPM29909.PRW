#Include "totvs.ch"
#Include "TopConn.ch"
#Include "fileio.ch"

/*/{Protheus.doc} PPM29909
Importação de CSV para alteração em lote de ativos (SN1)
@type User Function
@author Seu Nome
@since 29/11/2025
/*/
User Function PPM29909()
	LerArq()
Return

/*/{Protheus.doc} LerArq
Seleção do arquivo CSV para importação
@type Static Function
/*/
Static Function LerArq()
	Local aArea := GetArea()
	Private cArqOri := ""

	cArqOri := tFileDialog("CSV files (.csv)|.csv|TXT files (.txt)|.txt", 'Seleção de Arquivos', , , .F., )

	If !Empty(cArqOri)
		If File(cArqOri) .And. (Upper(SubStr(cArqOri, RAt('.', cArqOri) + 1, 3)) $ 'CSV|TXT')
			Processa({|| fImporta() }, "Importando Ativos...")
		Else
			MsgStop("Arquivo e/ou extensão inválida!", "Atenção")
		EndIf
	EndIf

	RestArea(aArea)
Return

/*/{Protheus.doc} fImporta
Processa a importação do CSV
@type Static Function
/*/
Static Function fImporta()
	Local cArqLog    := "zImpAtivos_" + dToS(Date()) + "_" + StrTran(Time(), ':', '-') + ".txt"
	Local nTotLinhas := 0
	Local cLinAtu    := ""
	Local nLinhaAtu  := 0
	Local aLinha     := {}
	Local oArquivo
	Local aLinhas
	Local aDados     := {}
	Private cDirLog  := "C:\logs_importacao\"
	Private cLog     := ""

	// Cria diretório de log se não existir
	If !ExistDir(cDirLog)
		MakeDir(cDirLog)
	EndIf

	cLog += "==== INÍCIO DA IMPORTAÇÃO DE ATIVOS ====" + CRLF
	cLog += "Arquivo: " + cArqOri + CRLF
	cLog += "Data/Hora: " + DToC(Date()) + " " + Time() + CRLF + CRLF

	oArquivo := FWFileReader():New(cArqOri)

	If (oArquivo:Open())
		If !(oArquivo:EoF())
			// Lê todas as linhas
			aLinhas := oArquivo:GetAllLines()
			nTotLinhas := Len(aLinhas)
			oArquivo:Close()

			ProcRegua(nTotLinhas)

			// Reabre para processar linha a linha
			oArquivo := FWFileReader():New(cArqOri)
			oArquivo:Open()

			While (oArquivo:HasLine())
				cLinAtu := oArquivo:GetLine()

				// Remove BOM da primeira linha
				If nLinhaAtu == 0
					cLinAtu := RemoveBOM(cLinAtu)
				EndIf

				aLinha := TrataLinhaCSV(cLinAtu, ";")

				If nLinhaAtu == 0
					// Linha de cabeçalho
					AAdd(aDados, aLinha)
					cLog += "Cabeçalho: " + cValToChar(Len(aLinha)) + " campos detectados" + CRLF
					cLog += "Campos: " + ArrayToStr(aLinha) + CRLF + CRLF
				Else
					// Linhas de dados
					AAdd(aDados, aLinha)
				EndIf

				nLinhaAtu++
				IncProc("Lendo linha " + cValToChar(nLinhaAtu) + "/" + cValToChar(nTotLinhas))
			EndDo

			cLog += "Total de linhas lidas: " + cValToChar(nLinhaAtu - 1) + CRLF + CRLF

			// Chama função de alteração em lote
			AlteraAtivos(aDados, cLog, cDirLog, cArqLog)

		Else
			MsgStop("Arquivo vazio!", "Atenção")
		EndIf

		oArquivo:Close()
	Else
		MsgStop("Não foi possível abrir o arquivo!", "Atenção")
	EndIf
Return

/*/{Protheus.doc} RemoveBOM
Remove BOM (Byte Order Mark) do início do arquivo
@type Static Function
/*/
Static Function RemoveBOM(cTexto)
	Local cBOM := Chr(239) + Chr(187) + Chr(191)
	If Left(cTexto, 3) == cBOM
		cTexto := SubStr(cTexto, 4)
	EndIf
Return cTexto

/*/{Protheus.doc} TrataLinhaCSV
Divide a linha CSV em array de campos
@type Static Function
/*/
Static Function TrataLinhaCSV(cLinha, cSeparador)
	Local aRet     := {}
	Local nPos     := 1
	Local nProxPos := 0
	Local cCampo   := ""

	// Adiciona separador no final se não existir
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

/*/{Protheus.doc} ArrayToStr
Converte array em string para log
@type Static Function
/*/
Static Function ArrayToStr(aArray)
	Local cRet := ""
	Local nI
	For nI := 1 To Len(aArray)
		cRet += aArray[nI]
		If nI < Len(aArray)
			cRet += ", "
		EndIf
	Next
Return cRet

/*/{Protheus.doc} AlteraAtivos
Processa alteração em lote dos ativos via ExecAuto
@type Static Function
/*/
Static Function AlteraAtivos(aDados, cLogInicial, cDirLog, cArqLog)
	Local nI, nJ
	Local aHeader := aDados[1]
	Local aLin
	Local cCampo, xValor
	Local nTotalProcessados := 0
	Local nTotalAlterados   := 0
	Local nTotalErros       := 0
	Local cCBase, cItem
	Local aCab, aItens
	Local nHandle := 0
	Local cBuffer := ""
	Local cBufferAcumulado := ""
	Local cMotivoErro := ""
	Local nPosCBase := 0
	Local nPosItem  := 0
	Private lMsErroAuto := .F.

	// Identifica posição dos campos chave
	nPosCBase := AScan(aHeader, {|x| AllTrim(Upper(x)) == "N1_CBASE"})
	nPosItem  := AScan(aHeader, {|x| AllTrim(Upper(x)) == "N1_ITEM"})

	If nPosCBase == 0 .Or. nPosItem == 0
		MsgStop("Campos N1_CBASE e N1_ITEM são obrigatórios no CSV!", "Erro")
		Return
	EndIf

	// Cria arquivo de log
	nHandle := FCreate(cDirLog + cArqLog, 0)
	If nHandle == -1
		MsgStop("Erro ao criar arquivo de log! Erro: " + cValToChar(FError()), "Atenção")
		Return
	EndIf

	// Grava cabeçalho no log
	FWrite(nHandle, cLogInicial)
	FWrite(nHandle, "Iniciando alteração de ativos..." + CRLF + CRLF)

	DbSelectArea("SN1")
	SN1->(DbSetOrder(1)) // N1_FILIAL+N1_CBASE+N1_ITEM

	ProcRegua(Len(aDados) - 1)

	// Processa cada linha do CSV
	For nI := 2 To Len(aDados)
		aLin := aDados[nI]
		nTotalProcessados++
		lMsErroAuto := .F.
		cMotivoErro := ""

		// Ajusta tamanho do array
		While Len(aLin) < Len(aHeader)
			AAdd(aLin, "")
		EndDo

		// Extrai chaves
		cCBase := PadR(AllTrim(aLin[nPosCBase]), TamSX3("N1_CBASE")[1])
		cItem  := PadR(AllTrim(aLin[nPosItem]), TamSX3("N1_ITEM")[1])

		// Valida se ativo existe
		If !SN1->(DbSeek(xFilial("SN1") + cCBase + cItem))
			nTotalErros++
			cMotivoErro := "Ativo não encontrado"
			cBufferAcumulado += "L" + PadL(cValToChar(nI-1), 5) + " - Base: " + AllTrim(cCBase) + " Item: " + AllTrim(cItem) + " - " + cMotivoErro + CRLF
			Loop
		EndIf

		// Monta array do ExecAuto
		aCab := {}
		aItens := {}

		For nJ := 1 To Len(aHeader)
			cCampo := AllTrim(Upper(aHeader[nJ]))
			xValor := AllTrim(aLin[nJ])

			// Converte tipos conforme necessário
			If !Empty(xValor)
				Do Case
				Case cCampo $ "N1_AQUISIC|N1_BAIXA" // Campos de data
					xValor := CToD(xValor)
				Case cCampo $ "N1_XICMS|N1_XVALPIS|N1_XCONFIS|N1_XBASEPI|N1_VORIG1|N1_VLAQUIS" // Campos numéricos
					xValor := Val(StrTran(xValor, ",", "."))
				Case cCampo == "N1_MESCPIS" // Campo inteiro
					xValor := Val(xValor)
				EndCase
			EndIf

			// Adiciona no array do cabeçalho
			AAdd(aCab, {cCampo, xValor, Nil})
		Next

		// Executa alteração via ExecAuto
		Begin Transaction
			MSExecAuto({|x,y,z| ATFA012(x,y,z)}, aCab, aItens, 4)

			If lMsErroAuto
				nTotalErros++
				DisarmTransaction()

				// Captura erro do ExecAuto
				cMotivoErro := "Erro no ExecAuto - verifique log de erros"
				cBufferAcumulado += "L" + PadL(cValToChar(nI-1), 5) + " - Base: " + AllTrim(cCBase) + " Item: " + AllTrim(cItem) + " - " + cMotivoErro + CRLF

				// Grava log detalhado do erro
				MostraErro(cDirLog, "Erro_L" + cValToChar(nI-1) + "" + AllTrim(cCBase) + "" + AllTrim(cItem) + ".txt")
			Else
				nTotalAlterados++

				If nTotalAlterados % 50 == 0
					cBufferAcumulado += "Alterados até agora: " + cValToChar(nTotalAlterados) + CRLF
				EndIf
			EndIf
		End Transaction

		// Grava buffer em lotes
		If Len(cBufferAcumulado) > 8000
			FWrite(nHandle, cBufferAcumulado)
			cBufferAcumulado := ""
		EndIf

		// Atualiza progresso
		If nTotalProcessados % 10 == 0
			IncProc("Processando " + cValToChar(nTotalProcessados) + "...")
		EndIf
	Next

	// Grava buffer restante
	If !Empty(cBufferAcumulado)
		FWrite(nHandle, cBufferAcumulado)
	EndIf

	// Resumo final
	cBuffer := CRLF + "========================================" + CRLF
	cBuffer += "RESUMO FINAL" + CRLF
	cBuffer += "========================================" + CRLF
	cBuffer += "Processados: " + cValToChar(nTotalProcessados) + CRLF
	cBuffer += "Alterados com sucesso: " + cValToChar(nTotalAlterados) + CRLF
	cBuffer += "Erros: " + cValToChar(nTotalErros) + CRLF
	cBuffer += "Caminho do LOG: C:\logs_importacao " + CRLF

	If nTotalProcessados > 0
		cBuffer += "Taxa de sucesso: " + cValToChar(Round((nTotalAlterados/nTotalProcessados)*100, 2)) + "%" + CRLF
	EndIf

	cBuffer += "========================================" + CRLF

	FWrite(nHandle, cBuffer)
	FClose(nHandle)

	MsgInfo("Importação finalizada!" + CRLF + CRLF + ;
		"Alterados: " + cValToChar(nTotalAlterados) + CRLF + ;
		"Erros: " + cValToChar(nTotalErros) + CRLF + CRLF + ;
		"Verifique o log para detalhes.", "Concluído")

	// Abre o log automaticamente
	ShellExecute("OPEN", cArqLog, "", cDirLog, 1)
Return
