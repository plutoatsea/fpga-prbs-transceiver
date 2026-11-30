# Introduction / Contexte

Le « pseudo-random bit sequence » (PRBS) est un code série répandue, de par sa grande immunité au bruit, dans les systèmes de transmissions tels les GPS et les communications satellites. Son immunité au bruit est due à la façon dont les données sont encodées. Le code PRBS est souvent généré à l’aide d’un registre à décalage dans lequel on intègre une valeur de retour. Ainsi, c’est la méthode utilisée dans ce laboratoire. De plus, on utilise parfois le code PRBS pour tester des équipements de transmission et mesurer le taux d’erreurs de tels équipements. Enfin, certaines méthodes de cryptage pour la transmission de signal vidéo numérique s’inspirent du PRBS.

# Structure

Le projet est constitué de trois modules différents tel qu’illustré ci-dessous. Ces derniers permettent de décoder une séquence reçue, de la transformer en PRBS, de la transmettre et enfin de recueillir l’information transmise. Le premier module doit décoder les séquences de bits et envoyer l’information, en code CBA, vers un émetteur. Le code CBA est un nombre sur trois bits qui permet de retrouver la séquence envoyée en série. La séquence de bits arrive par le signal S. De plus, le décodeur agit comme un convertisseur « série à parallèle ». Quant à l’émetteur, il doit transformer le CBA en PRBS. Le PRBS est envoyé dans un récepteur qui permet de retrouver le CBA d’origine pour ensuite reconstituer la séquence reçue.

![modules du systeme](./assets/image.png)

Afin de simplifier le fonctionnement, notre système est asservi à l’aide d’un signal SEQ de 1 kHz contrôlant le synchronisme entre les modules. L’horloge maîtresse est de 20 kHz donc chacune des machines aura 10 cycles d’horloge pour effectuer ses calculs avant que SEQ ne change d’état.

# Sequence des opérations du système

Le système fonctionne sur deux cycles de SEQ. Durant la partie basse du premier cycle, le décodeur doit être remis à zéro. Durant la partie haute de ce cycle, le décodeur analyse le signal d’entrée S et le convertit en signal CBA. Au cycle suivant, l’émetteur enregistre l’information CBA. La partie basse du deuxième cycle remet à zéro l’émetteur et le récepteur. Lors de la partie haute de ce cycle, l’information est transmise de l’émetteur au récepteur. Ce dernier établit le code envoyé et l’indique à la sortie CBA. 
Il faut donc deux cycles de SEQ pour que le signal soit converti en mode binaire (CBA) et transmis en utilisant une séquence de type PRBS. Naturellement, durant le deuxième cycle où l’émetteur envoie l’information au récepteur, le décodeur prépare l’information suivante. La figure ci-dessous montre cette séquence.

![sequence](./assets/image-1.png)

# Le décodeur

Le décodeur doit analyser les signaux d’entrée et fournir les sorties selon le comportement défini en agissant comme convertisseur série à parallèle. Lorsque le signal SEQ est à « 1 », on débute l’écoute de la séquence que l’on reçoit sur le signal S et lorsque la séquence est terminée, on envoie le code CBA en conséquence en sortie.

![decodeur-bin](./assets/image-2.png)

L’architecture suivante, correspondant à une machine à états finis de type Moore: 

![alt text](./assets/image-3.png)

RTL:

![alt text](./assets/image-4.png)

### Signaux du décodeur

![alt text](./assets/image-5.png)

# L'émetteur

L’émetteur a pour objectif de transformer le code CBA en code PRBS. Voici l'architecture:

![alt text](./assets/image-6.png)

Pour générer un code PRBS, nos bascules doivent s’initialiser avec une valeur différente de « 0 ». Sinon, la séquence sera toujours « 0000… ». Ainsi, on démarre la séquence en chargeant la valeur « 1 », et ce, dans toutes les bascules. Pour ce faire, l’entrée PRN d’une bascule D (DFF) est activée par le signal SEQ. Le système génère alors un code PRBS différent selon les portes OU_EX activées.

Enfin, les codes pour un système à 5 bascules sont les suivants :

![alt text](./assets/image-7.png)

Examinons le cas particulier où le code CBA = 000. La valeur des bascules à « 1 » ne change pas (« 1 » OU_EX « 0 »). On obtient donc la séquence PRBS « 111111 ». Par contre, si CBA = 100, le circuit équivalent est le suivant :

![alt text](./assets/image-8.png)

Puisque AB = 00, le OU_EX est complètement transparent et ne fait que passer la sortie de FFn-1 à FF1. Les quatre premiers bits de la séquence PRBS qui en découle sont « 1111 ». Cependant, entre FF1 et FF2, le C = 1 donnera toute l’importance au OU_EX. Puisque la sortie TX à ce moment est à « 1 » et que la valeur de FF1 est à « 1 », la sortie de FF2 prendra la valeur « 0 » au prochain coup d’horloge.

RTL:

![alt text](./assets/image-9.png)

### Signaux de l'émetteur

![alt text](./assets/image-10.png)

# Le récepteur

Le récepteur est un deuxième décodeur. Dans cette partie, nous devons faire une MÉF de type Moore qui analyse l’information reçue et établit le code CBA qui a été transmis. La même architecture de base que pour le décodeur peut être utilisée. Lorsque le signal SEQ passe à « 0 », le système est remis à zéro et la détection débute lorsque SEQ devient « 1 ». Nous devons, au moins, faire le diagramme d’états. Pour la réalisation, nous devons utiliser le langage VHDL. Il n’est donc pas nécessaire de générer les équations des circuits pour cette MÉF. Un code d’entrée invalide sur le décodeur donnera un CBA=110 au récepteur. Il faut aussi considérer que l’erreur pourrait se produire lors de la transmission entre l’émetteur et le récepteur. Le récepteur indiquera la réception d’un code PRBS invalide en mettant la sortie CBA=111. Nous pouvons ainsi différencier entre une erreur dans le code d’entrée et un fonctionnement inadéquat du système de transmission. Le récepteur est donc une MÉF de type Moore ayant le comportement illustré ci-dessous.

![alt text](./assets/image-11.png)

RTL: 

![alt text](./assets/image-12.png)

# Injection d'erreurs

Afin de pouvoir tester qu’une erreur de transmission force un CBA = 111 à la sortie, on doit introduire une porte OU_EX entre la sortie TX de l’émetteur et l’entrée S du récepteur. En laissant l’entrée ERREUR à « 0 », on obtient un fonctionnement normal, en la forçant à « 1 », cela modifie la séquence (inverse les bits) et crée une erreur de transmission.

![alt text](./assets/image-13.png)

RTL:

![alt text](./assets/image-14.png)