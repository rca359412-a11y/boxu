import React, { useState } from 'react';
import { Check, Play } from 'lucide-react';
import { Product } from '../lib/supabase';

interface HeroSectionProps {
  product: Product;
}

const HeroSection: React.FC<HeroSectionProps> = ({ product }) => {
  const [isVideoPlaying, setIsVideoPlaying] = useState(false);

  const handleVideoPlay = () => {
    setIsVideoPlaying(true);
  };

  return (
    <section className="bg-gradient-to-r from-black to-gray-800 text-white py-16 px-6">
      <div className="max-w-7xl mx-auto grid md:grid-cols-2 gap-12 items-center">
        <div className="space-y-8">
          <h1 className="text-4xl md:text-5xl font-bold leading-tight">
            {product.name.split('-')[0]} -
            <span className="block text-3xl md:text-4xl text-gray-300">
              {product.name.split('-')[1]}
            </span>
          </h1>
          
          <div className="bg-black p-6 rounded-lg border border-gray-700">
            <div className="text-3xl md:text-4xl font-bold text-white mb-2">
              {product.price.toFixed(3)} TND
            </div>
            <p className="text-gray-300">Prix spécial de lancement</p>
          </div>
          
          <button 
            onClick={() => document.getElementById('order-form')?.scrollIntoView({ behavior: 'smooth' })}
            className="bg-white text-black px-8 py-4 rounded-full font-semibold text-lg hover:bg-gray-100 transition-colors w-full md:w-auto"
          >
            Acheter Maintenant
          </button>
          
          <div className="space-y-3">
            <div className="flex items-center space-x-3">
              <Check size={20} className="text-green-400" />
              <span>Livraison dans toute la Tunisie</span>
            </div>
            <div className="flex items-center space-x-3">
              <Check size={20} className="text-green-400" />
              <span>Valeur supérieure au prix d&apos;achat</span>
            </div>
          </div>
        </div>
        
        <div className="flex justify-center">
          <div className="relative w-full max-w-lg">
            {!isVideoPlaying ? (
              <div className="relative">
                <img 
                  src="https://img-wrapper.vercel.app/image?url=https://img-wrapper.vercel.app/image?url=https://img-wrapper.vercel.app/image?url=https://placehold.co/500x400/000000/ffffff?text=Mystery+Box+Video"
                  alt="Mystery Box Video Preview"
                  className="rounded-xl shadow-2xl border border-gray-700 w-full h-auto"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent rounded-xl"></div>
                <button
                  onClick={handleVideoPlay}
                  className="absolute inset-0 flex items-center justify-center group"
                >
                  <div className="bg-white/20 backdrop-blur-sm rounded-full p-6 group-hover:bg-white/30 transition-all duration-300">
                    <Play size={48} className="text-white ml-2" />
                  </div>
                </button>
                <div className="absolute bottom-4 left-4 right-4">
                  <p className="text-white font-medium text-lg">Découvrez votre Mystery Box</p>
                  <p className="text-gray-300 text-sm">Cliquez pour voir le déballage</p>
                </div>
              </div>
            ) : (
              <div className="relative">
                <iframe
                  width="100%"
                  height="400"
                  src="https://www.youtube.com/embed/ajZAz1wCA04?autoplay=1&rel=0"
                  title="Mystery Box Unboxing"
                  frameBorder="0"
                  allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                  allowFullScreen
                  className="rounded-xl shadow-2xl border border-gray-700"
                ></iframe>
              </div>
            )}
          </div>
        </div>
      </div>
    </section>
  );
};

export default HeroSection;
