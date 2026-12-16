#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * User Function PPE62003
 *
 * Ponto de entrada Executado para reabertura de Ordem de Serviço.
 *
 * @author Carlos Moura
 * @since 16/05/2025
 * @version 1.0.0
 */
User Function PPE62003()
	Local lRet := .T.
	Local cOrdServ := ParamIXB[1]
	Local cCodBem   := space(TamSx3("T9_CODBEM")[1])


	dbSelectArea( 'STJ' )
	dbSetOrder( 1 )
	If dbSeek( FWxFilial( 'STJ' ) + cOrdServ )
		cCodBem := STJ->TJ_CODBEM
		DbSelectArea('ST9')
		ST9->(DbSetOrder(1))
		If ST9->(MsSeek(FWxFilial('ST9') + AvKey(cCodBem, 'T9_CODBEM')))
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
