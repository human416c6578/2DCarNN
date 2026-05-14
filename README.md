# Self-driving Car
## 2D Car Neural Network

<p align="right"><strong>Duminica Alex Vasile</strong></p>
<p align="right"><strong>Anul 1 GMRV</strong></p>

## Descriere proiect

Proiectul își propune realizarea unui simulator 2D în care o mașină învață autonom să parcurgă un circuit folosind inteligență artificială.  

Controlul mașinii este realizat de o rețea neuronală simplă care primește informații despre mediul înconjurător, precum:
- distanța față de pereții traseului;
- viteza curentă.

Pe baza acestor date, rețeaua decide:
- direcția;
- accelerația;
- frânarea.

## Algoritm genetic

Parametrii rețelei neuronale sunt optimizați printr-un algoritm genetic, care evoluează o populație de agenți de-a lungul mai multor generații.

Agenții sunt evaluați în funcție de:
- distanța parcursă;
- capacitatea de a evita coliziunile.

Cei mai performanți agenți sunt selectați pentru a genera noi soluții, permițând sistemului să învețe treptat să parcurgă traseul într-un mod eficient.
