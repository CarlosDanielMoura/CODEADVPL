#include 'totvs.ch'

/*/{Protheus.doc} U_PMN16601
   Visualização e Impressão de Etiquetas Livreto de Bordo
    @type  User Function
    @author Carlos Daniel
    @since 28/03/2025
    @version 1.0.0
/*/
User Function PMN16601
	Local nOpcPad           := 2
	Local aLegendas         := {}
	Private cCadastro       := "Etiquetas Livreto de Bordo"
	Private aRotina         := {}

	aadd(aLegendas, {"P30_XFLIMP == 'S'",   "BR_VERDE"      })
	aadd(aLegendas, {"P30_XFLIMP == 'N'",   "BR_VERMELHO"   })

	aadd( aRotina, { "Pesquisar"                                , "axPesqui"            , 0 , 1})
	aadd( aRotina, { "Visualizar"                               , "axVisual"            , 0 , 2})
	aadd( aRotina, { "Legendas"                                 , "PMN16601L"         	, 0 , 6})
	aadd( aRotina, { "Imprimir Etiqueta Livreto de Bordo"       , "U_PMN16602T"     	, 0 , 8})

	dbSelectArea( "P30" )
	P30->(dbSetOrder(1))
	PMN16601DA()
	mBrowse(,,,,"P30",,,,,nOpcPad,aLegendas)


Return

/*
  Função que vai criar a tela de legendas para o livreto de bordo.
*/
Static Function PMN16601L
	Local aLegendas := array(0)
	aAdd(aLegendas,{"BR_VERDE"      ,  "IMPRESSO"          })
	aAdd(aLegendas,{"BR_VERMELHO"   ,  "NÃO IMPRESSO"      })
	BrwLegenda("Status Etiqueta de Bordo", "Legenda para verificar se a etiqueta foi impressa", aLegendas)
Return

/*
	Função que faz a busca na tabela SC2 e popula a tabela P30 com os dados do livreto de bordo.
*/
Static Function PMN16601DA

	DbSelectArea("SC2")
	SC2->(DbSetOrder(1))
	SC2->(DbGoTop())

	DbSelectArea("SB1")
	SB1->(DbSetOrder(1))

	DbSelectArea("P30")
	P30->(DbSetOrder(1))

	While (!SC2->(Eof()))
		If (!Empty(SC2->C2_XCHASSI) .And. !Empty(SC2->C2_XMOTOR))

			If(SB1->(MsSeek(FwxFilial("SB1") + AvKey(SC2->C2_PRODUTO, "B1_COD"))) .And. SB1->B1_XVEICUL == "S")

				If(P30->(MsSeek(FwxFilial("P30") + AvKey(SC2->C2_OP, "P30_XOP") + SC2->C2_PRODUTO)))
					SC2->(DbSkip())
					Loop
				EndIf

				RecLock("P30", .T.)
				P30->P30_XCOD     	:= GetSxeNum("P30","P30_XCOD")
				P30->P30_XOP      	:= SC2->C2_OP
				P30->P30_XPROD     	:= SC2->C2_PRODUTO
				P30->P30_XDESC     	:= SB1->B1_DESC
				P30->P30_XCHASS    	:= SC2->C2_XCHASSI
				P30->P30_XNRMOT    	:= SC2->C2_XMOTOR
				P30->P30_XFLIMP 		:= "N"
				P30->(MsUnlock())

			EndIf
		EndIf

		SC2->(DbSkip())
	EndDo

	SB1->(DbCloseArea())
	SC2->(DbCloseArea())

Return


