class ChatBotService {
  static const List<_QaItem> _greetingsKb = [
    _QaItem(
      question: 'bonjour',
      answer:
          "Bonjour 👋 Je suis l'assistant santé de Med Assistant TN. Comment puis-je vous aider aujourd'hui ?",
    ),
    _QaItem(
      question: 'salut',
      answer:
          "Salut ! Comment puis-je vous aider avec votre santé aujourd'hui ?",
    ),
    _QaItem(
      question: 'bonsoir',
      answer:
          "Bonsoir. Je suis là pour répondre à vos questions santé ou vous aider avec l'application.",
    ),
    _QaItem(
      question: 'ça va',
      answer: "Je vais bien, merci 😊 Comment puis-je vous aider aujourd'hui ?",
    ),
    _QaItem(
      question: 'comment ça va',
      answer: "Je vais bien, merci. Comment puis-je vous aider ?",
    ),
    _QaItem(
      question: 'merci',
      answer:
          "Avec plaisir 😊 Si vous avez d'autres questions santé, je suis là pour vous aider.",
    ),
    _QaItem(
      question: 'merci beaucoup',
      answer: "Je vous en prie ! N'hésitez pas à poser d'autres questions.",
    ),
    _QaItem(
      question: 'au revoir',
      answer: "Au revoir 👋 Prenez soin de votre santé !",
    ),
    _QaItem(
      question: 'bonne nuit',
      answer: "Bonne nuit 🌙 Reposez-vous bien et prenez soin de votre santé.",
    ),
    _QaItem(
      question: 'bonne journée',
      answer: "Bonne journée ☀️ Prenez soin de vous !",
    ),
    _QaItem(
      question: 'qui es-tu',
      answer:
          "Je suis l'assistant virtuel de Med Assistant TN. Je peux vous aider avec des informations santé et l'utilisation de l'application.",
    ),
    _QaItem(
      question: 'que fais-tu',
      answer:
          "Je peux répondre à des questions santé simples et vous aider à utiliser les fonctionnalités de l'application.",
    ),
    _QaItem(
      question: 'aide',
      answer:
          "Je peux vous aider à gérer vos médicaments, vos rendez-vous médicaux et répondre à vos questions santé.",
    ),
    _QaItem(
      question: 'je ne comprends pas',
      answer:
          "Pas de problème. Pouvez-vous reformuler votre question pour que je puisse mieux vous aider ?",
    ),
    _QaItem(
      question: 'tu es un médecin',
      answer:
          "Non. Je suis un assistant virtuel. Mes réponses sont informatives et ne remplacent pas l'avis d'un médecin.",
    ),
  ];

  static const List<_QaItem> _faqKb = [
    _QaItem(
      question: "Que puis-je faire sur cette application ?",
      answer:
          "Med Assistant TN vous aide à gérer vos médicaments, suivre vos rendez-vous médicaux, enregistrer vos documents médicaux et poser des questions à l'assistant santé.",
    ),
    _QaItem(
      question: "Comment ajouter un médicament ?",
      answer:
          "Allez dans la section Médicaments, cliquez sur Ajouter puis entrez le nom du médicament, la dose et les horaires.",
    ),
    _QaItem(
      question: "Comment supprimer un médicament ?",
      answer:
          "Ouvrez la liste des médicaments, sélectionnez le médicament et appuyez sur supprimer.",
    ),
    _QaItem(
      question: "Comment ajouter un rendez-vous médical ?",
      answer:
          "Dans la section Rendez-vous, appuyez sur Ajouter un rendez-vous puis indiquez la date, l'heure et le nom du médecin.",
    ),
    _QaItem(
      question: "Comment modifier un rendez-vous ?",
      answer:
          "Ouvrez le rendez-vous dans la liste puis choisissez l'option modifier.",
    ),
    _QaItem(
      question: "Comment recevoir un rappel de médicament ?",
      answer:
          "Activez les notifications lorsque vous ajoutez un médicament afin de recevoir un rappel à l'heure prévue.",
    ),
    _QaItem(
      question: "Puis-je enregistrer mes analyses médicales ?",
      answer:
          "Oui, vous pouvez ajouter des documents dans la section Dossier médical.",
    ),
    _QaItem(
      question: "Puis-je scanner une ordonnance ?",
      answer:
          "Oui, utilisez la fonction scanner pour enregistrer une ordonnance avec la caméra.",
    ),
    _QaItem(
      question: "Comment trouver un médecin proche ?",
      answer:
          "La section Trouver un médecin utilise votre localisation pour afficher les médecins proches sur la carte.",
    ),
    _QaItem(
      question: "Puis-je voir l'historique de mes médicaments ?",
      answer:
          "Oui, l'application enregistre l'historique de vos médicaments dans votre dossier.",
    ),
    _QaItem(
      question: "J'ai de la fièvre, que faire ?",
      answer:
          "Reposez-vous, hydratez-vous et surveillez votre température. Si la fièvre dépasse 38.5°C ou dure plus de 48 heures, consultez un médecin.",
    ),
    _QaItem(
      question: "J'ai mal à la tête, que faire ?",
      answer:
          "Essayez de vous reposer et de boire de l'eau. Si la douleur est forte ou persistante, consultez un professionnel de santé.",
    ),
    _QaItem(
      question: "J'ai mal au ventre, que faire ?",
      answer:
          "Évitez les aliments lourds et reposez-vous. Si la douleur est intense ou continue, consultez un médecin.",
    ),
    _QaItem(
      question: "Que faire en cas de fatigue ?",
      answer:
          "Dormez suffisamment, hydratez-vous et adoptez une alimentation équilibrée.",
    ),
    _QaItem(
      question: "Pourquoi ai-je des vertiges ?",
      answer:
          "Les vertiges peuvent être causés par la fatigue, la déshydratation ou une baisse de tension.",
    ),
    _QaItem(
      question: "Que faire en cas de toux ?",
      answer:
          "Buvez des boissons chaudes et reposez-vous. Si la toux dure plus de quelques jours, consultez un médecin.",
    ),
    _QaItem(
      question: "Que faire en cas de rhume ?",
      answer:
          "Reposez-vous, hydratez-vous et prenez des médicaments adaptés si nécessaire.",
    ),
    _QaItem(
      question: "Quels sont les symptômes de la grippe ?",
      answer:
          "La grippe provoque généralement de la fièvre, de la fatigue, des douleurs musculaires et de la toux.",
    ),
    _QaItem(
      question: "Quand dois-je consulter un médecin ?",
      answer:
          "Si les symptômes sont graves, durent longtemps ou s'aggravent, consultez un médecin.",
    ),
    _QaItem(
      question: "Comment réduire le stress ?",
      answer:
          "Essayez la respiration profonde, l'exercice physique et un bon sommeil.",
    ),
    _QaItem(
      question: "Comment améliorer mon sommeil ?",
      answer:
          "Évitez les écrans avant de dormir et adoptez une routine de sommeil régulière.",
    ),
    _QaItem(
      question: "Pourquoi boire beaucoup d'eau est important ?",
      answer:
          "L'eau aide à maintenir le bon fonctionnement du corps et prévient la déshydratation.",
    ),
    _QaItem(
      question: "Que faire en cas de déshydratation ?",
      answer: "Buvez de l'eau régulièrement et reposez-vous.",
    ),
    _QaItem(
      question: "Comment garder une bonne santé ?",
      answer:
          "Ayez une alimentation équilibrée, faites du sport et dormez suffisamment.",
    ),
    _QaItem(
      question: "Que faire si j'oublie un médicament ?",
      answer:
          "Prenez-le dès que vous vous en souvenez sauf si l'heure de la prochaine dose est proche.",
    ),
    _QaItem(
      question: "Puis-je prendre plusieurs médicaments en même temps ?",
      answer:
          "Certains médicaments peuvent interagir. Consultez un médecin ou pharmacien.",
    ),
    _QaItem(
      question: "Pourquoi suivre ses médicaments est important ?",
      answer:
          "Cela aide à assurer l'efficacité du traitement et éviter les complications.",
    ),
    _QaItem(
      question: "Puis-je enregistrer plusieurs profils ?",
      answer: "Oui, l'application peut gérer plusieurs dossiers médicaux.",
    ),
    _QaItem(
      question: "Mes données sont-elles sécurisées ?",
      answer: "Oui, l'application protège vos données médicales.",
    ),
    _QaItem(
      question: "Comment modifier mon profil ?",
      answer: "Allez dans la section Profil puis modifiez vos informations.",
    ),
    _QaItem(
      question: "Puis-je ajouter mes allergies ?",
      answer:
          "Oui, vous pouvez ajouter vos allergies dans votre dossier médical.",
    ),
    _QaItem(
      question: "Puis-je ajouter mon groupe sanguin ?",
      answer: "Oui, le groupe sanguin peut être enregistré dans votre profil.",
    ),
    _QaItem(
      question: "Pourquoi enregistrer son dossier médical ?",
      answer:
          "Cela permet d'avoir toutes les informations médicales importantes au même endroit.",
    ),
    _QaItem(
      question: "Que faire en cas d'urgence médicale ?",
      answer:
          "Contactez immédiatement les services d'urgence ou rendez-vous à l'hôpital.",
    ),
    _QaItem(
      question: "Comment contacter un médecin rapidement ?",
      answer: "Utilisez la fonction Trouver un médecin proche.",
    ),
    _QaItem(
      question: "Puis-je recevoir des notifications santé ?",
      answer: "Oui, l'application peut envoyer des rappels et conseils santé.",
    ),
    _QaItem(
      question: "Comment ajouter une analyse médicale ?",
      answer: "Dans le dossier médical, utilisez l'option ajouter document.",
    ),
    _QaItem(
      question: "Comment supprimer un document médical ?",
      answer: "Ouvrez le document puis choisissez supprimer.",
    ),
    _QaItem(
      question: "Puis-je partager mon dossier médical ?",
      answer:
          "Oui, vous pouvez partager certains documents avec votre médecin.",
    ),
    _QaItem(
      question: "Pourquoi suivre ses rendez-vous ?",
      answer: "Cela permet de ne pas oublier les consultations importantes.",
    ),
    _QaItem(
      question: "Puis-je voir mes prochains rendez-vous ?",
      answer: "Oui, ils sont affichés dans la section rendez-vous.",
    ),
    _QaItem(
      question: "Comment annuler un rendez-vous ?",
      answer: "Ouvrez le rendez-vous et sélectionnez supprimer.",
    ),
    _QaItem(
      question: "Que faire si je me sens malade ?",
      answer:
          "Reposez-vous et consultez un professionnel de santé si les symptômes persistent.",
    ),
    _QaItem(
      question: "Quels sont les signes d'infection ?",
      answer: "Fièvre, fatigue, douleurs et parfois toux ou inflammation.",
    ),
    _QaItem(
      question: "Pourquoi consulter régulièrement un médecin ?",
      answer:
          "Les consultations permettent de prévenir et détecter certaines maladies.",
    ),
    _QaItem(
      question: "Comment garder un cœur en bonne santé ?",
      answer: "Faites du sport, mangez équilibré et évitez le stress.",
    ),
    _QaItem(
      question: "Pourquoi faire de l'exercice physique ?",
      answer: "Le sport améliore la santé du cœur, des muscles et du mental.",
    ),
    _QaItem(
      question: "Combien d'heures faut-il dormir ?",
      answer: "Un adulte doit dormir en moyenne entre 7 et 9 heures par nuit.",
    ),
    _QaItem(
      question: "Que faire en cas de douleur persistante ?",
      answer:
          "Si une douleur dure longtemps ou s'aggrave, consultez un médecin.",
    ),
    _QaItem(
      question: "Ces conseils remplacent-ils un médecin ?",
      answer:
          "Non. Les informations fournies sont indicatives et ne remplacent pas l'avis d'un professionnel de santé.",
    ),
  ];

  late final List<_QaItem> _knowledgeBase;

  ChatBotService() {
    _knowledgeBase = [..._greetingsKb, ..._faqKb];
  }

  Future<String> reply(String userMessage) async {
    final m = _normalize(userMessage);
    if (m.isEmpty) {
      return "Écris ta question et je te réponds.";
    }

    final exact = _exactMatch(m);
    if (exact != null) return exact.answer;

    final best = _bestMatch(m);
    if (best != null) return best.answer;

    return "Je n'ai pas trouvé une réponse exacte.\nEssaie avec des mots comme: médicament, dose, heure, fréquence, rendez-vous, date, lieu.";
  }

  _QaItem? _exactMatch(String normalizedMessage) {
    for (final item in _knowledgeBase) {
      if (_normalize(item.question) == normalizedMessage) {
        return item;
      }
    }
    return null;
  }

  _QaItem? _bestMatch(String normalizedMessage) {
    _QaItem? best;
    var bestScore = 0.0;

    for (final item in _knowledgeBase) {
      final score = _score(item, normalizedMessage);
      if (score > bestScore) {
        bestScore = score;
        best = item;
      }
    }

    if (bestScore < 0.25) return null;
    return best;
  }

  double _score(_QaItem item, String message) {
    final qTokens = _tokenize(item.question);
    final mTokens = _tokenize(message);

    if (qTokens.isEmpty || mTokens.isEmpty) return 0;

    final intersection = qTokens.intersection(mTokens).length;
    final union = qTokens.union(mTokens).length;
    return union == 0 ? 0 : intersection / union;
  }

  Set<String> _tokenize(String s) {
    final n = _normalize(s);
    if (n.isEmpty) return {};

    final parts = n.split(' ');
    final tokens = <String>{};

    for (final p in parts) {
      if (p.length <= 2) continue;
      tokens.add(p);
    }

    return tokens;
  }

  String _normalize(String s) {
    return s
        .toLowerCase()
        .replaceAll(RegExp(r"[^a-z0-9àâäçéèêëîïôöùûüÿ\s]"), ' ')
        .replaceAll(RegExp(r"\s+"), ' ')
        .trim();
  }
}

class _QaItem {
  final String question;
  final String answer;

  const _QaItem({required this.question, required this.answer});
}
