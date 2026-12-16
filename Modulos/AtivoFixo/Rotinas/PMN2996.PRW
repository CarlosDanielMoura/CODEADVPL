#include 'totvs.ch'
#include 'FwMvcDef.ch'
#Include "TopConn.ch"

/**
 * PMN2996
 *
 * Cadastro Grupo de Risco
 *
 * @author Carlos Daniel
 * @since 11/07/2025
 * @version 1.0.0
 */
User Function PMN2996()
	Local oBrowse := FwLoadBrw("PMN2996")
	oBrowse:Activate()
Return


/*
    Definio do Browse - Apresentação dos dados
*/
Static Function BrowseDef()
	Local oBrowse := FwMBrowse():New()

	oBrowse:SetAlias("CTA")
	oBrowse:SetDescription("Regras de Amarração")
	oBrowse:SetMenuDef("PMN2996")

Return oBrowse

/*
    Definio do Menu - Itens de menu
*/
Static Function MenuDef()
	Local aMenu := {}
	ADD OPTION aMenu TITLE 'Visualizar'                                 ACTION 'VIEWDEF.PMN2996'        OPERATION 2         ACCESS 0
	ADD OPTION aMenu TITLE 'Incluir'                                    ACTION 'VIEWDEF.PMN2996'        OPERATION 3         ACCESS 0
	ADD OPTION aMenu TITLE 'Alterar'                                    ACTION 'VIEWDEF.PMN2996'        OPERATION 4         ACCESS 0
	ADD OPTION aMenu TITLE 'Excluir'                                    ACTION 'VIEWDEF.PMN2996'        OPERATION 5         ACCESS 0
	ADD OPTION aMenu TITLE 'Imprimir'                                   ACTION 'VIEWDEF.PMN2996'        OPERATION 8         ACCESS 0
	ADD OPTION aMenu TITLE 'Importar Regras'                            ACTION 'U_PMN2996I()'						OPERATION 9         ACCESS 0

Return aMenu

/*
    Definio do Model - Regras de negócio e dados
*/
Static Function ModelDef()
	Local oModel := MPFormModel():New("PMN2996M")
	Local oStructCTA := FwFormStruct(1,"CTA")

	oModel:AddFields("CTAMASTER",Nil,oStructCTA)
	oModel:SetDescription("Regras de Amarração" )
	oModel:setPrimaryKey({})
Return oModel


Static Function ViewDef()
	Local oView := FwFormView():New()

	Local oStructCTA := FwFormStruct(2,"CTA")
	Local oModel     := FwLoadModel("PMN2996")

	oView:SetModel(oModel)
	oView:AddField("VIEW_CTA",oStructCTA, "CTAMASTER")

	oView:CreateHorizontalBox("TELA" , 100)
	oView:SetOwnerView("VIEW_CTA", "TELA")
	oView:SetCloseOnOk({|| .T.})
Return oView



	#include "totvs.ch"
	#include "protheus.ch"
	#include "topconn.ch"

/**
 * CARGAFUNDEP
 * Função para carga de dados de função e departamentos no protheus
 * (long_description)
 *
 * @author Carlos Daniel
 * @since 10/07/2025
 * @version 1.0.0
 */
User Function CARGAREGRAS()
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
	Local aArea      := GetArea()
	Local cArqLog    := "zImpCSV_" + dToS(Date()) + "_" + StrTran(Time(), ':', '-') + ".log"
	Local nTotLinhas := 0
	Local cLinAtu    := ""
	Local cValid     := ""
	Local nLinhaAtu  := 0
	Local aLinha     := {}
	Local oArquivo
	Local aLinhas
	Local aDados     := {}
	Private cDirLog  := "C:\logs_importacao\"
	Private cLog     := ""

	If ! ExistDir(cDirLog)
		MakeDir(cDirLog)
	EndIf

	cLog += "==== INÍCIO DA IMPORTAÇÃO ====" + CRLF
	cLog += "Arquivo: " + cArqOri + CRLF
	cLog += "Data/Hora: " + DToC(Date()) + " " + Time() + CRLF

	oArquivo := FWFileReader():New(cArqOri)

	If (oArquivo:Open())
		If ! (oArquivo:EoF())
			aLinhas := oArquivo:GetAllLines()
			nTotLinhas := Len(aLinhas)
			ProcRegua(nTotLinhas)

			oArquivo:Close()
			oArquivo := FWFileReader():New(cArqOri)
			oArquivo:Open()

			While (oArquivo:HasLine())
				cLinAtu := oArquivo:GetLine()

				// Função melhorada para tratar campos vazios
				aLinha := TrataLinhaCSV(cLinAtu, ";")

				If nLinhaAtu == 0
					AAdd(aDados, aLinha)
					cLog += "Cabeçalho lido: " + cLinAtu + CRLF
					cLog += "Total de campos no cabeçalho: " + cValToChar(Len(aLinha)) + CRLF

					cValid := ValidSx3(aLinha)
					cLog += cValid
					If !Empty(cValid)
						cLog += "Importação interrompida devido a campos inválidos no cabeçalho." + CRLF
						MemoWrite(cDirLog + cArqLog, cLog)
						MsgStop("Importação interrompida! Verifique o log para detalhes.", "Erro de Cabeçalho")
						oArquivo:Close()
						RestArea(aArea)
						Return
					EndIf
					AAdd(aDados, aLinha)
					cLog += "Linha " + cValToChar(nLinhaAtu) + " lida: " + cLinAtu + CRLF
					cLog += "Total de campos na linha: " + cValToChar(Len(aLinha)) + CRLF
				EndIf

				nLinhaAtu++
				IncProc("Analisando linha " + cValToChar(nLinhaAtu) + " de " + cValToChar(nTotLinhas) + "...")
			EndDo

			cLog += "Total de linhas processadas (exceto cabeçalho): " + cValToChar(nLinhaAtu-1) + CRLF
			cLog += "==== FIM DA IMPORTAÇÃO ====" + CRLF

			// Chama rotina de inclusão dinâmica
			ImportaFunDep(aDados, @cLog)

			MemoWrite(cDirLog + cArqLog, cLog)
			ShellExecute("OPEN", cArqLog, "", cDirLog, 1)
		Else
			MsgStop("Arquivo não tem conteúdo!", "Atenção")
			cLog += "Arquivo não tem conteúdo!" + CRLF
			MemoWrite(cDirLog + cArqLog, cLog)
			ShellExecute("OPEN", cArqLog, "", cDirLog, 1)
		EndIf

		oArquivo:Close()
	Else
		MsgStop("Arquivo não pode ser aberto!", "Atenção")
		cLog += "Arquivo não pode ser aberto!" + CRLF
		MemoWrite(cDirLog + cArqLog, cLog)
		ShellExecute("OPEN", cArqLog, "", cDirLog, 1)
	EndIf

	RestArea(aArea)
Return

// Função para tratar campos vazios no CSV
Static Function TrataLinhaCSV(cLinha, cSeparador)
	Local aRet := {}
	Local nPos := 1
	Local nProxPos := 0
	Local cCampo := ""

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

/*/
	Valida Campos Cargos e Departamentos
	@param aCampoCab Array com os nomes dos campos do cabeçalho
/*/
Static Function ValidSx3(aCampoCab)
	Local nAtual  := 1
	Local cLog    := ""

	FOR nAtual := 1 to Len(aCampoCab)
		DbSelectArea("CTA")
		If FieldPos(aCampoCab[nAtual]) == 0
			cLog += "Campo '" + aCampoCab[nAtual] + "' não encontrado na estrutura CTA." + CRLF
		EndIf
	NEXT
	QAC->(DbCloseArea())
Return cLog


Static Function ImportaFunDep(aDados, cLog)
	Local nI, nJ
	Local aHeader := aDados[1]
	Local aLin
	Local cCampo, xValor
	Local nTotalProcessados := 0
	Local nTotalIncluidos := 0
	Local nTotalIgnorados := 0
	Local lLinhaValida := .T.
	Local cFuncaoChave := ""

	DbSelectArea("CTA")
	QAC->(DbSetOrder(1)) // QAC_FILIAL+QAC_FUNCAO

	For nI := 2 To Len(aDados)
		aLin := aDados[nI]
		nTotalProcessados++
		lLinhaValida := .T.

		cLog += "----------------------------------------" + CRLF
		cLog += "Processando linha " + cValToChar(nI-1) + ":" + CRLF
		cLog += "Total de campos no cabeçalho: " + cValToChar(Len(aHeader)) + CRLF
		cLog += "Total de campos na linha: " + cValToChar(Len(aLin)) + CRLF

		// Ajusta o array aLin para ter o mesmo tamanho do aHeader
		While Len(aLin) < Len(aHeader)
			AAdd(aLin, "")
		EndDo

		// Identifica o código da função no CSV
		cFuncaoChave := ""
		For nJ := 1 To Len(aHeader)
			If aHeader[nJ] == "QAC_FUNCAO"
				cFuncaoChave := AllTrim(aLin[nJ])
				Exit
			EndIf
		Next

		cLog += "Chave de busca (Função): '" + cFuncaoChave + "'" + CRLF
		cLog += "Filial compartilhada: '" + xFilial("QAC") + "'" + CRLF

		// Busca pela chave: xFilial("QAC") + Função
		// Para filial compartilhada, xFilial("QAC") retorna ""
		If QAC->(DbSeek(xFilial("QAC") + PadR(Upper(cFuncaoChave), TamSX3("QAC_FUNCAO")[1])))
			cLog += "Registro já existe - linha ignorada" + CRLF
			cLog += "Função encontrada: " + QAC->QAC_FUNCAO + " | Descrição: " + QAC->QAC_DESC + CRLF
			nTotalIgnorados++
		Else
			cLog += "Registro não existe - validando campos..." + CRLF

			// PRIMEIRO: Valida todos os campos ANTES de incluir
			For nJ := 1 To Len(aHeader)
				If nJ <= Len(aLin)
					cCampo := aHeader[nJ]
					xValor := aLin[nJ]

					// Validações específicas por campo


					// Adicione outras validações aqui se necessário
					// If cCampo == "QAC_CARGO" .And. !Empty(AllTrim(xValor))
					//     If !ExistCpo("SRJ", AllTrim(xValor))
					//         cLog += "ERRO: Cargo '" + AllTrim(xValor) + "' não existe" + CRLF
					//         lLinhaValida := .F.
					//     EndIf
					// EndIf
				EndIf
			Next

			// SEGUNDO: Só inclui se TODOS os campos forem válidos
			If lLinhaValida
				cLog += "Todos os campos válidos - incluindo registro" + CRLF

				RecLock("QAC", .T.)

				For nJ := 1 To Len(aHeader)
					cCampo := aHeader[nJ]
					xValor := ""

					If nJ <= Len(aLin)
						xValor := aLin[nJ]
					EndIf

					// Tratamento especial para campos obrigatórios
					If cCampo == "QAC_FILIAL"
						// Para filial compartilhada, sempre usa xFilial("QAC")
						xValor := xFilial("QAC")
						cLog += "Campo QAC_FILIAL definido como: '" + xValor + "' (compartilhada)" + CRLF
					EndIf

					// Verifica se o campo existe na estrutura
					If FieldPos(cCampo) > 0
						FieldPut(FieldPos(cCampo), xValor)
						cLog += "Campo " + cCampo + " = '" + cValToChar(xValor) + "'" + CRLF
					Else
						cLog += "Campo '" + cCampo + "' não existe na QAC" + CRLF
					EndIf
				Next

				MsUnlock()
				nTotalIncluidos++
				cLog += "Registro incluído com sucesso!" + CRLF
			Else
				nTotalIgnorados++
				cLog += "LINHA IGNORADA devido a valores inválidos" + CRLF
			EndIf
		EndIf
	Next

	cLog += "----------------------------------------" + CRLF
	cLog += "Resumo do processamento:" + CRLF
	cLog += "Total de linhas processadas: " + cValToChar(nTotalProcessados) + CRLF
	cLog += "Total de registros incluídos: " + cValToChar(nTotalIncluidos) + CRLF
	cLog += "Total de linhas ignoradas: " + cValToChar(nTotalIgnorados) + CRLF
	cLog += "----------------------------------------" + CRLF

Return



