import React, { useState, useEffect } from 'react';
import Header from '../components/Header';
import HeroSection from '../components/HeroSection';
import OrderForm from '../components/OrderForm';
import StepsSection from '../components/StepsSection';
import FAQSection from '../components/FAQSection';
import Footer from '../components/Footer';
import { supabase, type Product } from '../lib/supabase';
import { Loader2 } from 'lucide-react';

const HomePage: React.FC = () => {
  const [product, setProduct] = useState<Product | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchProduct = async () => {
      try {
        const { data, error } = await supabase
          .from('products')
          .select('*')
          .eq('is_active', true)
          .single();

        if (error) throw error;
        setProduct(data);
      } catch (error) {
        console.error('Error fetching product:', error);
      } finally {
        setLoading(false);
      }
    };

    fetchProduct();
  }, []);

  if (loading) {
    return (
      <div className="min-h-screen bg-white flex items-center justify-center">
        <Loader2 className="h-12 w-12 animate-spin text-black" />
      </div>
    );
  }

  if (!product) {
    return (
      <div className="min-h-screen bg-white flex items-center justify-center text-center p-8">
        <h1 className="text-2xl font-bold text-black">
          Le produit est actuellement indisponible.
          <br />
          Veuillez réessayer plus tard.
        </h1>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-white">
      <Header />
      <HeroSection product={product} />
      <OrderForm product={product} />
      <StepsSection />
      <FAQSection />
      <Footer />
    </div>
  );
};

export default HomePage;
