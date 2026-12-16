#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * PPE62000
 * FUNÇÃO PONTO DE ENTRADA QUE IRÁ SER CHAMADO NO PROTHEUS QUANDO O.S CORRETIVA FOR CRIADA IRÁ PARA FLEGAR O 
  CAMPO NO CADASTRO DE INSTRUMENTOS DA METEOROLOGIA
 *
 * @author Carlos Daniel  
 * @since 05/05/2025
 * @version 1.0.0
 */
User Function PPE62000()
	Local lRet := .T.

	DbSelectArea('ST9')
	ST9->(DbSetOrder(1))

	If (M->TJ_SITUACA == 'L')
		If ST9->(MsSeek(FWxFilial('ST9') + AvKey(M->TJ_CODBEM, 'T9_CODBEM')))
			DbSelectArea('QM2')
			QM2->(DbSetOrder(9))
			If QM2->(MsSeek(FWxFilial('QM2') + AvKey(ST9->T9_CHAPA, 'QM2_CODBEM')))
				If RecLock('QM2',.F.)
					QM2->QM2_STATUS := 'M'
					QM2->(MsUnlock())
				EndIf
				QM2->(DbCloseArea())
			EndIf
		EndIf
		ST9->(DbCloseArea())
	EndIf

Return lRet




