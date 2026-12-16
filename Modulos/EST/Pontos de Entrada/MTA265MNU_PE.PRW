#INCLUDE "PROTHEUS.CH"
#INCLUDE "PRTOPDEF.CH"


/*/{Protheus.doc} MTA265MNU
Ponto de entrada para customização do Menu da rotina MATA265 - Enderçar Produto
@type user function
@author Carlos Daniel
@since 02/03/2026
@version 1.0.0
@see https://tdn.totvs.com.br/pages/releaseview.action?pageId=1002483935
/*/
User Function MTA265MNU()
	aAdd(aRotina,{ "Estornar por Lote", "u_PMN11751()", 0 , 7, 0, .F.})
Return
