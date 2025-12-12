import React from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter as Router, Routes, Route, Link } from 'react-router-dom';
import { createSlice, configureStore } from '@reduxjs/toolkit';
import { Provider, useSelector, useDispatch } from 'react-redux';

// ====================================================================
// PARTE 1: DATOS (PRODUCTS.JS)
// ====================================================================

const PLANTS = [
  { id: 1, name: 'Monstera Deliciosa', price: 35.00, category: 'Tropical', image: 'm_img.jpg' },
  { id: 2, name: 'Pilea Peperomioides', price: 18.50, category: 'Suculentas', image: 'p_img.jpg' },
  { id: 3, name: 'Sansevieria Trifasciata', price: 25.00, category: 'Resistentes', image: 's_img.jpg' },
  { id: 4, name: 'Ficus Lyrata (Violín)', price: 60.00, category: 'Tropical', image: 'f_img.jpg' },
  { id: 5, name: 'Cactus Cebra (Haworthia)', price: 12.00, category: 'Suculentas', image: 'h_img.jpg' },
  { id: 6, name: 'Zamioculcas Zamiifolia (Planta Z)', price: 40.00, category: 'Resistentes', image: 'z_img.jpg' },
];

// ====================================================================
// PARTE 2: REDUX (STORE Y SLICE)
// ====================================================================

const cartSlice = createSlice({
  name: 'cart',
  initialState: {
    items: [], // Array de objetos { id, nombre, precio, cantidad, image }
    totalQuantity: 0,
    totalAmount: 0,
  },
  reducers: {
    addItemToCart: (state, action) => {
      const newItem = action.payload; // { id, name, price, image }
      const existingItem = state.items.find(item => item.id === newItem.id);

      state.totalQuantity++;
      state.totalAmount = parseFloat((state.totalAmount + newItem.price).toFixed(2));

      if (!existingItem) {
        state.items.push({
          id: newItem.id,
          name: newItem.name,
          price: newItem.price,
          quantity: 1,
          image: newItem.image, // Aseguramos que la imagen se guarde
        });
      } else {
        existingItem.quantity++;
      }
    },
    decrementItemQuantity: (state, action) => {
      const id = action.payload;
      const existingItem = state.items.find(item => item.id === id);

      if (!existingItem) return;

      state.totalQuantity--;
      state.totalAmount = parseFloat((state.totalAmount - existingItem.price).toFixed(2));

      if (existingItem.quantity === 1) {
        state.items = state.items.filter(item => item.id !== id);
      } else {
        existingItem.quantity--;
      }
    },
    removeItemFromCart: (state, action) => {
      const id = action.payload;
      const existingItem = state.items.find(item => item.id === id);

      if (existingItem) {
        state.totalQuantity -= existingItem.quantity;
        const subtotalToRemove = existingItem.price * existingItem.quantity;
        state.totalAmount = parseFloat((state.totalAmount - subtotalToRemove).toFixed(2));
        state.items = state.items.filter(item => item.id !== id);
      }
    },
  },
});

const { addItemToCart, decrementItemQuantity, removeItemFromCart } = cartSlice.actions;

const store = configureStore({
  reducer: {
    cart: cartSlice.reducer,
  },
});

// ====================================================================
// PARTE 3: COMPONENTES
// ====================================================================

// 7. CABECERA
function Header() {
  const totalItems = useSelector(state => state.cart.totalQuantity); 

  return (
    <header style={{ 
      display: 'flex', 
      justifyContent: 'space-between', 
      padding: '15px 30px', 
      background: '#f0f0f0', 
      borderBottom: '1px solid #ccc' 
    }}>
      <div style={{ fontWeight: 'bold', fontSize: '1.2em' }}>Green Oasis Plants</div>
      
      {/* 7. Navegación a cualquiera de las otras páginas */}
      <nav>
        <Link to="/" style={{ marginRight: '20px' }}>Inicio</Link>
        <Link to="/products" style={{ marginRight: '20px' }}>Productos</Link>
        
        {/* 7. Icono del carrito con valor */}
        <Link to="/cart" style={{ textDecoration: 'none', color: 'black' }}>
          🛒 Carrito ({totalItems}) 
        </Link>
      </nav>
    </header>
  );
}

// 5. PÁGINA DE DESTINO
function LandingPage() {
  return (
    <div style={{ 
      backgroundImage: 'url("https://via.placeholder.com/1200x600?text=Fondo+de+Plantas")', // 1. Imagen de fondo
      backgroundSize: 'cover',
      minHeight: '80vh', 
      display: 'flex',
      flexDirection: 'column',
      justifyContent: 'center',
      alignItems: 'center',
      color: 'white',
      textShadow: '2px 2px 4px #000000'
    }}>
      <h1 style={{ fontSize: '3em' }}>Green Oasis Plants</h1> {/* 1. Nombre de la empresa */}
      <p style={{ maxWidth: '600px', margin: '20px 0' }}>
        En Green Oasis, creemos que cada hogar merece un toque de naturaleza. 
        Ofrecemos las plantas de interior más saludables y únicas para transformar 
        cualquier espacio en un santuario de calma y belleza. {/* 1. Párrafo sobre la empresa */}
      </p>
      <Link to="/products">
        <button style={{ padding: '10px 30px', fontSize: '1.2em', cursor: 'pointer' }}>
          Comenzar
        </button> {/* 2. Botón "Comenzar" */}
      </Link>
    </div>
  );
}

// 4. PÁGINA DE LISTADO DE PRODUCTOS (ProductCard es interno aquí)
function ProductList() {
  const dispatch = useDispatch();
  const cartItems = useSelector(state => state.cart.items);

  const ProductCard = ({ plant }) => {
    const isAdded = cartItems.some(item => item.id === plant.id);

    const handleAddToCart = () => {
      // 6. Comportamiento: El icono del carrito aumenta en uno.
      // 6. Comportamiento: La planta se añade a la cesta.
      dispatch(addItemToCart(plant));
    };

    return (
      <div style={{ border: '1px solid #ddd', borderRadius: '8px', padding: '15px', margin: '10px', width: '250px', boxShadow: '2px 2px 5px rgba(0,0,0,0.1)' }}>
        <img 
          src={`https://via.placeholder.com/150x150?text=${plant.name}`} 
          alt={plant.name} 
          style={{ width: '100%', height: 'auto', borderRadius: '5px' }} 
        /> {/* 2. Miniatura */}
        <h3>{plant.name}</h3> {/* 2. Nombre */}
        <p style={{ fontWeight: 'bold' }}>${plant.price.toFixed(2)}</p> {/* 2. Precio */}
        
        <button 
          onClick={handleAddToCart}
          disabled={isAdded} // 6. Comportamiento: El botón se desactiva
          style={{ width: '100%', padding: '10px', backgroundColor: isAdded ? '#ccc' : '#4CAF50', color: 'white', border: 'none', borderRadius: '5px', cursor: 'pointer' }}
        >
          {isAdded ? 'Añadido' : 'Añadir a la Cesta'} {/* 6. Botón Añadir a la cesta */}
        </button>
      </div>
    );
  };

  const categories = PLANTS.reduce((acc, plant) => {
    if (!acc[plant.category]) acc[plant.category] = [];
    acc[plant.category].push(plant);
    return acc;
  }, {});

  return (
    <div style={{ padding: '20px' }}>
      <h2 style={{ borderBottom: '2px solid #333', paddingBottom: '10px' }}>Nuestras Plantas de Interior</h2>
      
      {/* 1. Agrupar las plantas en al menos tres categorías */}
      {Object.entries(categories).map(([category, plants]) => (
        <div key={category} style={{ marginBottom: '30px' }}>
          <h3 style={{ color: '#006400' }}>{category}</h3>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: '20px' }}>
            {plants.map(plant => (
              <ProductCard key={plant.id} plant={plant} /> // 2. Seis plantas únicas
            ))}
          </div>
        </div>
      ))}
    </div>
  );
}

// 8. PÁGINA DEL CARRITO (CartItem es interno aquí)
function CartPage() {
  const cart = useSelector(state => state.cart);
  const itemsInCart = cart.items;
  const dispatch = useDispatch();

  // Componente interno para cada ítem del carrito
  const CartItem = ({ item }) => {
    const handleIncrement = () => dispatch(addItemToCart(item)); // 4. Botón de incremento
    const handleDecrement = () => dispatch(decrementItemQuantity(item.id)); // 5. Botón de disminución
    const handleRemove = () => dispatch(removeItemFromCart(item.id)); // 6. Botón de eliminación

    return (
      <div style={{ display: 'flex', alignItems: 'center', borderBottom: '1px dotted #ccc', padding: '15px 0' }}>
        
        {/* 3. Miniatura, nombre y precio unitario */}
        <div style={{ flex: 3, display: 'flex', alignItems: 'center' }}>
          <img 
            src={`https://via.placeholder.com/50x50?text=${item.name.substring(0, 4)}`} 
            alt={item.name} 
            style={{ width: '50px', height: '50px', marginRight: '15px' }} 
          />
          <div>
            <div style={{ fontWeight: 'bold' }}>{item.name}</div>
            <div>Precio Unitario: ${item.price.toFixed(2)}</div>
          </div>
        </div>
        
        {/* 4. Botón de incremento y 5. Botón de disminución */}
        <div style={{ flex: 2, display: 'flex', alignItems: 'center' }}>
          <button onClick={handleDecrement} style={{ margin: '0 5px' }}>-</button>
          <span style={{ fontWeight: 'bold' }}>{item.quantity}</span>
          <button onClick={handleIncrement} style={{ margin: '0 5px' }}>+</button>
          <button onClick={handleRemove} style={{ marginLeft: '15px', color: 'red' }}>🗑️</button> {/* 6. Botón de eliminación */}
        </div>
        
        <div style={{ flex: 1, textAlign: 'right', fontWeight: 'bold' }}>
          ${(item.price * item.quantity).toFixed(2)}
        </div>
      </div>
    );
  };

  if (itemsInCart.length === 0) {
    return (
      <div style={{ padding: '50px', textAlign: 'center' }}>
        <h2>Tu Carrito Está Vacío</h2>
        <Link to="/products">
          <button style={{ padding: '10px 20px', marginTop: '20px', cursor: 'pointer' }}>
            Continuar Comprando
          </button> {/* 9. Botón de continuar comprando */}
        </Link>
      </div>
    );
  }

  return (
    <div style={{ padding: '20px', maxWidth: '900px', margin: '0 auto' }}>
      <h2>Resumen del Carrito</h2>
      
      {/* Encabezados */}
      <div style={{ display: 'flex', justifyContent: 'space-between', fontWeight: 'bold', borderBottom: '2px solid black', padding: '10px 0' }}>
        <div style={{ flex: 3 }}>Producto</div>
        <div style={{ flex: 2 }}>Cantidad / Control</div>
        <div style={{ flex: 1, textAlign: 'right' }}>Subtotal</div>
      </div>

      {/* Lista de artículos */}
      {itemsInCart.map(item => <CartItem key={item.id} item={item} />)}
      
      {/* Resumen final */}
      <div style={{ marginTop: '20px', textAlign: 'right' }}>
        <p>Total de Artículos: **{cart.totalQuantity}**</p> {/* 1. Número total de plantas */}
        <h3 style={{ borderTop: '1px solid #333', paddingTop: '10px' }}>
          Costo Total: **${cart.totalAmount.toFixed(2)}** {/* 2. Coste total */}
        </h3>
      </div>

      {/* Botones de acción */}
      <div style={{ marginTop: '30px', display: 'flex', justifyContent: 'space-between' }}>
        <Link to="/products">
          <button style={{ padding: '10px 20px', cursor: 'pointer' }}>
            Continuar Comprando
          </button> {/* 9. Botón de continuar comprando */}
        </Link>
        
        <button 
          onClick={() => alert("¡Próximamente disponible! El checkout está en desarrollo.")}
          style={{ padding: '10px 20px', backgroundColor: '#007BFF', color: 'white', border: 'none', cursor: 'pointer' }}
        >
          Proceder al Pago
        </button> {/* 7. Botón de pago */}
      </div>
    </div>
  );
}

// ====================================================================
// PARTE 4: COMPONENTE PRINCIPAL Y RENDERIZADO
// ====================================================================

function App() {
  return (
    <Router>
      <Header /> {/* 7. Aparece en ambas páginas */}
      <main>
        <Routes>
          <Route path="/" element={<LandingPage />} /> {/* 5. Página de destino */}
          <Route path="/products" element={<ProductList />} /> {/* 4. Página de listado */}
          <Route path="/cart" element={<CartPage />} /> {/* 8. Página del carrito */}
        </Routes>
      </main>
    </Router>
  );
}

// --------------------------------------------------------------------
// Renderizado de la Aplicación
// --------------------------------------------------------------------
const container = document.getElementById('root');
if (container) {
  const root = createRoot(container);
  root.render(
    <React.StrictMode>
      <Provider store={store}>
        <App />
      </Provider>
    </React.StrictMode>
  );
}
// --------------------------------------------------------------------

export default App;
// NOTA: Si usas un entorno como CodeSandbox o tu propio proyecto,
// este código debe ir en tu archivo principal (ej. index.js o App.jsx) 
// y se debe asegurar que el <div id="root"> existe en tu index.html.
