import React, { useState } from 'react';
import { ChevronDown, ChevronUp } from 'lucide-react';

const FAQSection: React.FC = () => {
  const [openIndex, setOpenIndex] = useState<number | null>(null);

  const faqs = [
    {
      question: 'Qu&apos;est-ce qu&apos;une Mystery Box ?',
      answer: 'Une Mystery Box est une boîte contenant des produits surprises dont la valeur totale dépasse toujours le prix d&apos;achat. C&apos;est l&apos;excitation de la découverte garantie !'
    },
    {
      question: 'Combien de temps prend la livraison ?',
      answer: 'La livraison prend généralement entre 3 à 5 jours ouvrables dans toute la Tunisie. Vous recevrez un SMS de confirmation avec le numéro de suivi.'
    },
    {
      question: 'Puis-je retourner ma Mystery Box ?',
      answer: 'Les Mystery Boxes ne peuvent pas être retournées en raison de leur nature surprise. Cependant, nous garantissons que la valeur des produits dépasse le prix d&apos;achat.'
    },
    {
      question: 'Quels types de produits puis-je recevoir ?',
      answer: 'Nos Mystery Boxes contiennent une variété de produits de qualité : électronique, accessoires, produits de beauté, gadgets et bien plus encore !'
    },
    {
      question: 'Comment puis-je payer ma commande ?',
      answer: 'Le paiement se fait à la livraison (cash on delivery). Vous payez directement au livreur lors de la réception de votre Mystery Box.'
    }
  ];

  const toggleFAQ = (index: number) => {
    setOpenIndex(openIndex === index ? null : index);
  };

  return (
    <section className="py-16 px-6 bg-gray-50">
      <div className="max-w-4xl mx-auto">
        <h2 className="text-3xl md:text-4xl font-bold text-center text-black mb-12">
          Questions fréquentes
        </h2>
        
        <div className="space-y-4">
          {faqs.map((faq, index) => (
            <div key={index} className="bg-white rounded-lg border border-gray-200 overflow-hidden">
              <button
                onClick={() => toggleFAQ(index)}
                className="w-full px-6 py-4 text-left flex justify-between items-center hover:bg-gray-50 transition-colors"
              >
                <span className="font-semibold text-black">{faq.question}</span>
                {openIndex === index ? (
                  <ChevronUp size={20} className="text-gray-600" />
                ) : (
                  <ChevronDown size={20} className="text-gray-600" />
                )}
              </button>
              {openIndex === index && (
                <div className="px-6 pb-4">
                  <p className="text-gray-600">{faq.answer}</p>
                </div>
              )}
            </div>
          ))}
        </div>
      </div>
    </section>
  );
};

export default FAQSection;
