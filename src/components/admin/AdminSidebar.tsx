import React from 'react';
import { useAuth } from '../../contexts/AuthContext';
import { 
  LayoutDashboard, 
  ShoppingBag, 
  BarChart3, 
  Settings, 
  Users, 
  Package, 
  Plug, 
  Bell,
  LogOut
} from 'lucide-react';

interface AdminSidebarProps {
  activeSection: string;
  setActiveSection: (section: string) => void;
}

const AdminSidebar: React.FC<AdminSidebarProps> = ({ activeSection, setActiveSection }) => {
  const { signOut } = useAuth();

  const menuItems = [
    { id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard },
    { id: 'orders', label: 'Commandes', icon: ShoppingBag },
    { id: 'products', label: 'Produits', icon: Package },
    { id: 'customers', label: 'Clients', icon: Users },
    { id: 'statistics', label: 'Statistiques', icon: BarChart3 },
    { id: 'settings', label: 'Paramètres', icon: Settings },
    { id: 'integrations', label: 'Intégrations', icon: Plug },
    { id: 'clion', label: 'Clion', icon: Bell }
  ];

  return (
    <aside className="w-64 bg-black text-white h-screen flex flex-col">
      <div>
        <div className="p-6">
          <h2 className="text-2xl font-bold">
            <span className="text-white">BOX</span>
            <span className="text-gray-400">U</span>
            <span className="text-sm text-gray-400 block">Admin</span>
          </h2>
        </div>
        
        <nav className="mt-8">
          {menuItems.map((item) => (
            <button
              key={item.id}
              onClick={() => setActiveSection(item.id)}
              className={`w-full flex items-center px-6 py-3 text-left hover:bg-gray-800 transition-colors ${
                activeSection === item.id ? 'bg-gray-800 border-r-2 border-white' : ''
              }`}
            >
              <item.icon size={20} className="mr-3" />
              {item.label}
            </button>
          ))}
        </nav>
      </div>
      <div className="mt-auto p-6">
        <button
          onClick={signOut}
          className="w-full flex items-center px-6 py-3 text-left text-gray-300 hover:bg-gray-800 hover:text-white transition-colors rounded-lg"
        >
          <LogOut size={20} className="mr-3" />
          Déconnexion
        </button>
      </div>
    </aside>
  );
};

export default AdminSidebar;
