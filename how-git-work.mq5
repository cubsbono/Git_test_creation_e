//+------------------------------------------------------------------+
//|                                              how-git-work.mq5    |
//|                                             Copyright 03-10-2025 |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 03-10-2025"
#property link      "https://www.mql5.com"
#property version   "1.02"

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
   
   // Initialisation du générateur de nombres aléatoires avec le temps machine actuel
   MathSrand(GetTickCount());
   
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

   // 2. Récupération des prix actuels
   MqlTick latest_price;
   if(!SymbolInfoTick(_Symbol, latest_price))
     {
      Print("Erreur lors de la récupération des prix actuels.");
      return;
     }

   // 3. Détermination de la direction de manière aléatoire
   // MathRand() retourne une valeur entre 0 et 32767. Le modulo 2 (%) limite le résultat à 0 ou 1.
   int randomDirection = MathRand() % 2; 
   
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double price = 0.0;
   double sl = 0.0;
   double tp = 0.0;
   
   // 0 = ACHAT (BUY), 1 = VENTE (SELL)
   if(randomDirection == 0)
     {
      price = latest_price.ask;
      sl = (InpStopLossPoints > 0) ? (price - (InpStopLossPoints * point)) : 0.0;
      tp = (InpTakeProfitPoints > 0) ? (price + (InpTakeProfitPoints * point)) : 0.0;
      
      price = NormalizeDouble(price, _Digits);
      sl    = NormalizeDouble(sl, _Digits);
      tp    = NormalizeDouble(tp, _Digits);
      
      if(trade.Buy(InpLotSize, _Symbol, price, sl, tp, "Git EA Random Buy"))
        {
         Print("Position ACHAT ouverte de manière aléatoire. Ticket: ", trade.ResultOrder());
        }
      else
        {
         Print("Échec de l'ACHAT aléatoire. Code erreur: ", trade.ResultRetcode());
        }
     }
   else // randomDirection == 1
     {
      price = latest_price.bid;
      sl = (InpStopLossPoints > 0) ? (price + (InpStopLossPoints * point)) : 0.0;
      tp = (InpTakeProfitPoints > 0) ? (price - (InpTakeProfitPoints * point)) : 0.0;
      
      price = NormalizeDouble(price, _Digits);
      sl    = NormalizeDouble(sl, _Digits);
      tp    = NormalizeDouble(tp, _Digits);
      
      if(trade.Sell(InpLotSize, _Symbol, price, sl, tp, "Git EA Random Sell"))
        {
         Print("Position VENTE ouverte de manière aléatoire. Ticket: ", trade.ResultOrder());
        }
      else
        {
         Print("Échec de la VENTE aléatoire. Code erreur: ", trade.ResultRetcode());
        }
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