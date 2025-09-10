import React from 'react';
import { ShoppingCart, Truck, Gift } from 'lucide-react';

const StepsSection: React.FC = () => {
  const steps = [
    {
      icon: ShoppingCart,
      title: 'Commandez votre Boxu',
      description: 'Remplissez le formulaire et confirmez votre commande'
    },
    {
      icon: Truck,
      title: 'Attendez la livraison',
      description: 'Livraison rapide en 3-5 jours dans toute la Tunisie'
    },
    {
      icon: Gift,
      title: 'Découvrez votre surprise',
      description: 'Déballez et profitez de vos produits mystères'
    }
  ];

  return (
    <section className="py-16 px-6 bg-white">
      <div className="max-w-6xl mx-auto">
        <h2 className="text-3xl md:text-4xl font-bold text-center text-black mb-12">
          Comment ça marche ?
        </h2>
        
        <div className="grid md:grid-cols-3 gap-8">
          {steps.map((step, index) => (
            <div key={index} className="text-center">
              <div className="bg-black text-white w-20 h-20 rounded-full flex items-center justify-center mx-auto mb-6">
                <step.icon size={32} />
              </div>
              <h3 className="text-xl font-semibold text-black mb-3">
                {step.title}
              </h3>
              <p className="text-gray-600">
                {step.description}
              </p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
};

export default StepsSection;
