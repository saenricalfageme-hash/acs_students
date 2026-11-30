package baseNoStates.requests;

import org.json.JSONObject;

// Petició que arriba al servidor des del simulador o de l'app. Cada tipus de
// petició és una classe que implementa aquesta interfície: RequestReader (un
// lector de targeta d'una porta), RequestArea (una acció sobre totes les portes
// d'una àrea) i RequestRefresh (demanar l'estat de totes les portes).
// El servidor les tracta totes igual: crida process() per executar-la i després
// answerToJson() per obtenir la resposta que s'envia al client.
public interface Request {
  JSONObject answerToJson();

  String toString();

  void process();
}
