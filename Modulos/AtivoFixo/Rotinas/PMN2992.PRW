#include 'totvs.ch'
#include 'FwMvcDef.ch'
#Include "TopConn.ch"

/**
 * PMN2992
 *
 * Cadastro de Modelo
 *
 * @author Carlos Daniel
 * @since 11/07/2025
 * @version 1.0.0
 */
User Function PMN2992()
	Local oBrowse := FwLoadBrw("PMN2992")
	oBrowse:Activate()
Return


/*
    Definio do Browse - Apresentação dos dados
*/
Static Function BrowseDef()
	Local oBrowse := FwMBrowse():New()

	oBrowse:SetAlias("Z25")
	oBrowse:SetDescription("Cadastrar Modelo")
	oBrowse:SetMenuDef("PMN2992")

Return oBrowse

/*
    Definio do Menu - Itens de menu
*/
Static Function MenuDef()
	Local aMenu := {}
	ADD OPTION aMenu TITLE 'Visualizar'                                 ACTION 'VIEWDEF.PMN2992'        OPERATION 2         ACCESS 0
	ADD OPTION aMenu TITLE 'Incluir'                                    ACTION 'VIEWDEF.PMN2992'        OPERATION 3         ACCESS 0
	ADD OPTION aMenu TITLE 'Alterar'                                    ACTION 'VIEWDEF.PMN2992'        OPERATION 4         ACCESS 0
	ADD OPTION aMenu TITLE 'Excluir'                                    ACTION 'VIEWDEF.PMN2992'        OPERATION 5         ACCESS 0
	ADD OPTION aMenu TITLE 'Imprimir'                                   ACTION 'VIEWDEF.PMN2992'        OPERATION 8         ACCESS 0
Return aMenu

/*
    Definio do Model - Regras de negócio e dados
*/
Static Function ModelDef()
	Local oModel := MPFormModel():New("PMN2992M")
	Local oStructZ25 := FwFormStruct(1,"Z25")

	oModel:AddFields("Z25MASTER",Nil,oStructZ25)
	oModel:SetDescription("Cadastrar Modelo" )
	oModel:setPrimaryKey({})

	oStructZ25:SetProperty("Z25_COD"	, 		MODEL_FIELD_WHEN	, 	{|| lWhenAlter()}	)
	oStructZ25:SetProperty("Z25_COD"	, 		MODEL_FIELD_VALID	, 	{|| lValid()		} )
	oModel:SetVldActivate({|oModel| fPreVld(oModel)})
Return oModel

/*
    Definio da View - Interface visual
*/
Static Function ViewDef()
	Local oView := FwFormView():New()

	Local oStructZ25 := FwFormStruct(2,"Z25")
	Local oModel     := FwLoadModel("PMN2992")

	oView:SetModel(oModel)
	oView:AddField("VIEW_Z25",oStructZ25, "Z25MASTER")

	oView:CreateHorizontalBox("TELA" , 100)
	oView:SetOwnerView("VIEW_Z25", "TELA")

	oView:SetCloseOnOk({|| .T.})
Return oView


Static Function fPreVld(oModel)

	Local lRet := .T.
	Local lExiste := .F.
	Local nOpc := oModel:GetOperation()
	Local cQuerySN1 := ""


	cQuerySN1 += " SELECT COUNT(*) AS TOTAL " + CRLF
	cQuerySN1 += " FROM " + RetSqlName("SN1") + " " + CRLF
	cQuerySN1 += " WHERE N1_XMODELO = '" +  Z25_COD + "' "+  CRLF
	cQuerySN1 += "   AND D_E_L_E_T_ <> '*' "

	TCQuery cQuerySN1 New Alias "QRY_SN1"

	If !QRY_SN1->(EoF())
		If (QRY_SN1->TOTAL > 0)
			lExiste := .T.
		EndIf
	EndIf

	If (nOpc == MODEL_OPERATION_DELETE)
		If lExiste
			ExibeHelp("Help", "Não é possivel excluir cor que ja está cadastrada no item do Ativo Fixo", "Para realizar a exclusão desvincule a cor do item do Ativo Fixo.")
			lRet := .F.
		EndIf
	EndIf

	QRY_SN1->(DbCloseArea())

Return lRet



Static Function lWhenAlter()
	Local oModel    := FWModelActive()
	Local lRet 			:= .T.
	Local nOpc 			:= oModel:GetOperation()


	If(nOpc == MODEL_OPERATION_UPDATE)
		lRet := .F.
	EndIf
Return lRet


Static Function lValid()
	Local oModel  := FWModelActive()
	Local nOpc 		:= oModel:GetOperation()
	Local cModelo := oModel:GetValue("Z25MASTER","Z25_COD")
	Local lRet 		:= .T.
	Local lExiste := .F.

	Local cQueryZ25 := ""
	cQueryZ25 += " SELECT Z25_COD AS MODELO " + CRLF
	cQueryZ25 += " FROM " + RetSqlName("Z25") + " " + CRLF
	cQueryZ25 += " WHERE Z25_COD = '" +  cModelo + "' "+  CRLF
	cQueryZ25 += "  AND D_E_L_E_T_ <> '*' "

	TCQuery cQueryZ25 New Alias "QRY_Z25"

	If !QRY_Z25->(EoF())
		If (UPPER(AllTrim(QRY_Z25->MODELO)) == UPPER(AllTrim(cModelo)))
			lExiste := .T.
		EndIf
	EndIf

	If (nOpc == MODEL_OPERATION_INSERT)
		If lExiste
			ExibeHelp("Help", "Modelo já cadastrada", "A Modelo informada já está cadastrada no sistema.")
			lRet := .F.
		Else

		EndIf
	EndIf
	QRY_Z25->(DbCloseArea())
Return lRet






