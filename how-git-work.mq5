//+------------------------------------------------------------------+
//|                                              how-git-work.mq5    |
//|                                             Copyright 03-10-2025 |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 03-10-2025"
#property link      "https://www.mql5.com"
#property version   "1.01"

// On inclut la classe standard de trading pour manipuler les ordres proprement
#include <Trade\Trade.mqh>
CTrade trade;

//--- Paramètres d'entrée réglables
input group "--- Paramètres de Trading ---"
input double   InpLotSize        = 0.01;       // Volume du lot
input int      InpStopLossPoints = 200;        // Stop Loss en Points (ex: 200 points = 20 pips)
input int      InpTakeProfitPoints= 400;       // Take Profit en Points (ex: 400 points = 40 pips)
input ulong    InpMagicNumber    = 123456;     // Identifiant unique de l'EA

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   // On configure le Magic Number pour que l'EA reconnaisse ses propres positions
   trade.SetExpertMagicNumber(InpMagicNumber);
   
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//---
   
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   // 1. Sécurité : Vérifier si une position est déjà ouverte sur ce symbole par cet EA
   if(PositionsTotal() > 0)
     {
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         if(PositionGetSymbol(i) == _Symbol)
           {
            if(PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
              {
               // Une position existe déjà pour cet EA sur ce symbole, on ne fait rien
               return;
              }
           }
        }
     }

   // 2. Récupération des prix actuels (Sécurité : pas de variables globales obsolètes)
   MqlTick latest_price;
   if(!SymbolInfoTick(_Symbol, latest_price))
     {
      Print("Erreur lors de la récupération des prix actuels.");
      return;
     }

   // 3. Calcul des niveaux de prix pour un achat (Buy) de test
   double ask = latest_price.ask;
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   
   double sl = (InpStopLossPoints > 0) ? (ask - (InpStopLossPoints * point)) : 0.0;
   double tp = (InpTakeProfitPoints > 0) ? (ask + (InpTakeProfitPoints * point)) : 0.0;

   // Arrondir les prix selon les exigences du courtier (Important pour l'Or)
   ask = NormalizeDouble(ask, _Digits);
   sl  = NormalizeDouble(sl, _Digits);
   tp  = NormalizeDouble(tp, _Digits);

   // 4. Envoi de l'ordre d'achat
   if(trade.Buy(InpLotSize, _Symbol, ask, sl, tp, "Git EA Initial Trade"))
     {
      Print("Position ouverte avec succès. Ticket: ", trade.ResultOrder());
     }
   else
     {
      Print("Échec de l'ouverture de position. Code erreur: ", trade.ResultRetcode());
     }
  }
//+------------------------------------------------------------------+
//| Trade function                                                   |
//+------------------------------------------------------------------+
void OnTrade()
  {
//---
   
  }
//+------------------------------------------------------------------+