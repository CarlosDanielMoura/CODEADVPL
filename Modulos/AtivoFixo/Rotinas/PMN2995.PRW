#include 'totvs.ch'
#include 'FwMvcDef.ch'
#Include "TopConn.ch"

/**
 * PMN2995
 *
 * Cadastro Grupo de Risco
 *
 * @author Carlos Daniel
 * @since 11/07/2025
 * @version 1.0.0
 */
User Function PMN2995()
	Local oBrowse := FwLoadBrw("PMN2995")
	oBrowse:Activate()
Return


/*
    Definio do Browse - Apresentação dos dados
*/
Static Function BrowseDef()
	Local oBrowse := FwMBrowse():New()

	oBrowse:SetAlias("Z28")
	oBrowse:SetDescription("Cadastrar Grupo de Risco")
	oBrowse:SetMenuDef("PMN2995")

Return oBrowse

/*
    Definio do Menu - Itens de menu
*/
Static Function MenuDef()
	Local aMenu := {}
	ADD OPTION aMenu TITLE 'Visualizar'                                 ACTION 'VIEWDEF.PMN2995'        OPERATION 2         ACCESS 0
	ADD OPTION aMenu TITLE 'Incluir'                                    ACTION 'VIEWDEF.PMN2995'        OPERATION 3         ACCESS 0
	ADD OPTION aMenu TITLE 'Alterar'                                    ACTION 'VIEWDEF.PMN2995'        OPERATION 4         ACCESS 0
	ADD OPTION aMenu TITLE 'Excluir'                                    ACTION 'VIEWDEF.PMN2995'        OPERATION 5         ACCESS 0
	ADD OPTION aMenu TITLE 'Imprimir'                                   ACTION 'VIEWDEF.PMN2995'        OPERATION 8         ACCESS 0
Return aMenu

/*
    Definio do Model - Regras de negócio e dados
*/
Static Function ModelDef()
	Local oModel := MPFormModel():New("PMN2995M")
	Local oStructZ28 := FwFormStruct(1,"Z28")

	oModel:AddFields("Z28MASTER",Nil,oStructZ28)
	oModel:SetDescription("Cadastrar Grupo de Risco" )
	oModel:setPrimaryKey({})

	oStructZ28:SetProperty("Z28_COD"	, 		MODEL_FIELD_WHEN	, 	{|| lWhenAlter()}	)
	oStructZ28:SetProperty("Z28_COD"	, 		MODEL_FIELD_VALID	, 	{|| lValid()		} )
	oModel:SetVldActivate({|oModel| fPreVld(oModel)})
Return oModel

/*
    Definio da View - Interface visual
*/
Static Function ViewDef()
	Local oView := FwFormView():New()

	Local oStructZ28 := FwFormStruct(2,"Z28")
	Local oModel     := FwLoadModel("PMN2995")

	oView:SetModel(oModel)
	oView:AddField("VIEW_Z28",oStructZ28, "Z28MASTER")

	oView:CreateHorizontalBox("TELA" , 100)
	oView:SetOwnerView("VIEW_Z28", "TELA")
	oView:SetCloseOnOk({|| .T.})
Return oView


Static Function fPreVld(oModel)
	Local lRet := .T.
	Local lExiste := .F.
	Local nOpc := oModel:GetOperation()



	Local cQuerySN1 := ""

	cQuerySN1 += " SELECT COUNT(*) AS TOTAL " + CRLF
	cQuerySN1 += " FROM " + RetSqlName("SN1") + " " + CRLF
	cQuerySN1 += " WHERE N1_GRPRISC = '" +  Z28_COD + "' "+  CRLF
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
	Local cGrupo 	:= oModel:GetValue("Z28MASTER","Z28_COD")
	Local lRet 		:= .T.
	Local lExiste := .F.

	Local cQueryZ28 := ""
	cQueryZ28 			+= " SELECT Z28_COD AS GRUPO " 						+ CRLF
	cQueryZ28 			+= " FROM " + RetSqlName("Z28") 	+ " " 	+ CRLF
	cQueryZ28 			+= " WHERE Z28_COD = '" +  cGrupo 	+ "' "	+ CRLF
	cQueryZ28 			+= "  AND D_E_L_E_T_ <> '*' "

	TCQuery cQueryZ28 New Alias "QRY_Z28"

	If !QRY_Z28->(EoF())
		If (UPPER(AllTrim(QRY_Z28->AREA)) == UPPER(AllTrim(cGrupo)))
			lExiste := .T.
		EndIf
	EndIf

	If (nOpc == MODEL_OPERATION_INSERT)
		If lExiste
			ExibeHelp("Help", "Grupo de Risco já cadastrada", "Grupo de Risco informada já está cadastrada no sistema.")
			lRet := .F.
		Else

		EndIf
	EndIf
	QRY_Z28->(DbCloseArea())
Return lRet






