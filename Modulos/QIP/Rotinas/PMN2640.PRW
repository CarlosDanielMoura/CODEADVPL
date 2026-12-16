#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"
#include "FwMvcDef.ch"

/*/{Protheus.doc} PMN2640
		Funo que exibe a tela de Estao de Apontamento.
@type user function
@author Carlos Daniel
@since 17/04/2025
@version 1.0.0
/*/

User Function PMN2640
	Local aArea := GetArea()
	Private oBrowse := FWmBrowse():New()
	Private aRotina := MenuDef()

	oBrowse:AddLegend("Z07->Z07_MSBLQL == '1'", "RED", "Estação Inativa", "1")
	oBrowse:AddLegend("Z07->Z07_MSBLQL == '2'", "GREEN", "Estação Ativa", "1")

	oBrowse:AddLegend("!U_fExistQ2(Z07->Z07_IDEST)", "ORANGE", "Estação Ativa - Sem Q2", "2")
	oBrowse:AddLegend("U_fExistQ2(Z07->Z07_IDEST)"	, "GRAY", "Estação Ativa - Com Q2", "2")

	oBrowse:SetAlias('Z07')
	oBrowse:SetDescription('Estação de Apontamento')

	oBrowse:Activate()
	RestArea(aArea)
Return

/*
		Menu def - Funo que retorna o objeto do menu.
*/

Static Function MenuDef()
	Local aRotina := {}
	ADD OPTION aRotina Title 'Pesquisar'  Action 'VIEWDEF.PMN2640' OPERATION 1 ACCESS 0
	ADD OPTION aRotina Title 'Visualizar' Action 'VIEWDEF.PMN2640' OPERATION 2 ACCESS 0
	ADD OPTION aRotina Title 'Incluir'    Action 'VIEWDEF.PMN2640' OPERATION 3 ACCESS 0
	ADD OPTION aRotina Title 'Alterar'    Action 'VIEWDEF.PMN2640' OPERATION 4 ACCESS 0
	ADD OPTION aRotina Title 'Excluir'    Action 'VIEWDEF.PMN2640' OPERATION 5 ACCESS 0
	ADD OPTION aRotina Title 'Imprimir'   Action 'VIEWDEF.PMN2640' OPERATION 8 ACCESS 0
	ADD OPTION aRotina Title 'Copiar'     Action 'VIEWDEF.PMN2640' OPERATION 9 ACCESS 0
Return aRotina

/*
		Model def - Funo que retorna o objeto de model.
*/

Static Function ModelDef()
	Local oModel 				:= Nil
	Local oStPai 				:= FWFormStruct(1, 'Z07')
	Local oStFilho 			:= FWFormStruct(1, 'Z08')
	Local aZ08Rel 			:= {}
	Local fCommit 			:= {|oModel| fCommit(oModel)}

	oModel := MPFormModel():New('PMN264M', , , fCommit)
	oModel:AddFields('Z07MASTER',,oStPai)
	oModel:AddGrid('Z08DETAIL','Z07MASTER',oStFilho,,,,)

	aAdd(aZ08Rel, { 'Z08_FILIAL', 'xFilial("Z07")' 	})
	aAdd(aZ08Rel, { 'Z08_COD'   , 'Z07_COD'       	})
	aAdd(aZ08Rel, { 'Z08_IDEST' , 'Z07_IDEST'     	})

	oStPai:SetProperty("Z07_IDEST", MODEL_FIELD_WHEN, {|| lWhen(4)})
	oStPai:SetProperty("Z07_DTCAD", MODEL_FIELD_WHEN, {|| lWhen(4)})

	oStFilho:SetProperty('Z08_USER'	,   	MODEL_FIELD_VALID,   FwBuildFeature(STRUCT_FEATURE_VALID,   'ExistCpo("QAA", 	M->Z08_USER)')	)

	oModel:SetRelation('Z08DETAIL', aZ08Rel, Z08->(IndexKey(1)))
	oModel:GetModel('Z08DETAIL'):SetUniqueLine({'Z08_USER'})
	oModel:SetPrimaryKey({'Z07_FILIAL','Z07_IDEST'})


	oModel:SetVldActivate({|oModel| fPreVld(oModel)})
	oModel:SetDescription("Estação de Apontamento")
	oModel:GetModel('Z07MASTER'):SetDescription('Estao de Apontamento')
	oModel:GetModel('Z08DETAIL'):SetDescription('Dados de Usuário')

Return oModel

/*
		View def - Funo que retorna o objeto de view.
*/

Static Function ViewDef()
	Local oModel
	Local oStrZ07
	Local oStrZ08
	Local oView

	oStrZ07 := FWFormStruct(2, 'Z07')
	oStrZ08 := FWFormStruct(2, 'Z08')
	oModel  := FWLoadModel('PMN2640')
	oView   := FWFormView():New()

	oStrZ08:RemoveField("Z08_IDEST")
	oStrZ08:RemoveField("Z08_COD")

	oView:SetModel(oModel)
	oView:AddField('Z07MASTER', oStrZ07, 'Z07MASTER')
	oView:AddGrid('Z08DETAIL',  oStrZ08, 'Z08DETAIL')

	oView:AddIncrementView('Z08DETAIL', 'Z08_ITEM')

	oView:CreateHorizontalBox('CABEC', 30)
	oView:CreateHorizontalBox('GRID', 70)

	oView:SetOwnerView('Z07MASTER', 'CABEC')
	oView:SetOwnerView('Z08DETAIL', 'GRID')

	oView:SetViewProperty('Z08DETAIL', 'GRIDSEEK', {.T.})

	oView:EnableTitleView('Z07MASTER','Estao de Apontamento')
	oView:EnableTitleView('Z08DETAIL','Usurios')

Return oView

/*
	Função que verifica se o registro pode ser cadastrado ou alterado e salva na tabela SX5-> Q2.
*/

Static Function fCommit(oModel)
	Local nOperation := oModel:GetOperation()
	Local cEstacaoID := FWFldGet('Z07_IDEST')
	Local cDescricao := FWFldGet('Z07_DESC')
	Local lExist     := ExistReg(cEstacaoID)
	Local cModuloID  := FWFldGet('Z07_MODULO')
	Local cDescMod   := ""
	Local lCommit    := .T.


	If nOperation == 3

		DbSelectArea("Z07")
		DbSetOrder(2)
		If DbSeek(FWxFilial("Z07") + cEstacaoID)
			oModel:setErrorMessage(,,,,'Atenção','Já existe uma estação de apontamento com este código na filial.')
			Return .F.
		EndIf

		If lExist
			oModel:setErrorMessage(,,,,'Atenção','Não possível cadastrar a estação de Apontamento, pois ela estão cadastrada em Laboratórios')
			Return .F.
		Else
			If FWFormCommit(oModel)
				cDescMod := AllTrim(cDescricao) + " - " + cModuloID
				FwPutSX5(,"Q2", cEstacaoID,cDescMod,cDescMod,cDescMod)
			Else
				oModel:setErrorMessage(,,,,'Atenção','Erro ao cadastrar a estação de Apontamento')
			EndIf
		EndIf

	ElseIf nOperation == 4
		If lExist
			cDescMod := AllTrim(cDescricao) + " - " + cModuloID
			FwPutSX5(,"Q2", cEstacaoID,cDescMod,cDescMod,cDescMod)
			lCommit := FWFormCommit(oModel)
		EndIf

	ElseIf nOperation == 5
		lCommit := FWFormCommit(oModel)
	EndIf

Return lCommit

/*
	Função que retorna o valor do campo de acordo com a operao se pode ser alterado ou no.
*/

Static Function lWhen(nField)
	Local lWhen := .F.
	Local oModel := FwModelActive()
	Local lInclui := oModel:GetOperation() == 4

	Do Case
	Case nField == 4
		Return !lInclui
	End Case

Return lWhen


Static function fPreVld(oModel)
	Local nOperation := oModel:GetOperation()
	Local lExist     := ExistReg(Z07->Z07_IDEST)
	Local lValid     := .T.

	If nOperation == 5
		If lExist
			oModel:setErrorMessage(,,,,'Atenção','Para excluir a estação de apontamento, é necessário abrir um chamado no Help Desk solicitando a exclusão do registro na tabela Q2. Somente após isso será possível remover a estação corretamente.')
			lValid := .F.
		EndIf
	EndIf
Return (lValid)

User Function fExistQ2(cEstacaoID)
	Local lExist := .F.
	Local aRegistro

	If !Empty(cEstacaoID)
		aRegistro := FWGetSX5("Q2", cEstacaoID)
		lExist := Len(aRegistro) > 0
	EndIf

Return lExist



/*	
	Função que verifica se existe o registro na tabela Q2.
*/

Static Function ExistReg(cEstacaoID)

	Local lExist     := .F.
	Local aRegistro

	If !Empty(cEstacaoID)
		aRegistro := FWGetSX5("Q2",cEstacaoID)
		If(Len(aRegistro) > 0)
			lExist := .T.
		Else
			lExist := .F.
		EndIf
	EndIf

Return lExist



