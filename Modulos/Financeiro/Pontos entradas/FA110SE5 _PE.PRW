/*/{Protheus.doc} FA110SE5
O ponto de entrada FA110SE5 será utilizado na gravação de dados complementares na baixa a receber automática. Será executado após gravar o SE5.
@type user function
@author Carlos Daniel	
@since 12/05/2026
@version 1.0.0
@see https://tdn.totvs.com/pages/releaseview.action?pageId=6071172
/*/
User Function FA110SE5()
	If (CMOTBX == 'DEB CONCES')
		If EXISTBLOCK("PPE75603")
			EXECBLOCK("PPE75603")
		EndIf
	EndIf

Return
