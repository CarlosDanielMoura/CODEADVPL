#include "protheus.ch"
#include "rwmake.ch"

/*/{Protheus.doc} FA070CA2
O ponto de entrada FA070CA4 sera executado apos confirmacao do cancelamento da baixa do contas a receber.

.T./.F. - Se retornar .F. a baixa não poderá ser cancelada.
@type user function
@author Carlos Daniel
@since 18/12/2025
@version 1.0.1
@history 14/12/2026, Dhalton Marcelino (dm809144), HD731093 - PPE75602 chamado em todo cancelamento, sem depender do parametro HP_MOTBAIX (motivo da ultima baixa do sistema, nao da baixa cancelada).
@see https://tdn.totvs.com/pages/releaseview.action?pageId=6071588
/*/
User Function FA070CA4()
	Local uRet := .T.

	// HD731093 - O PPE75602 localiza na SE5 o debito MIT/SUZ do proprio titulo
	// e retorna .T. quando nao ha movimento a estornar.
	If EXISTBLOCK("PPE75602")
		uRet := EXECBLOCK("PPE75602")
	EndIf

Return (uRet)
