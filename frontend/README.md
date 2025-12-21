# Frontend Layer

This directory contains the presentation layer of the Expense Tracker application—the user interface that users interact with directly.

## Structure

```
frontend/
├── index.html          # Main HTML page
├── css/
│   └── style.css      # Premium CSS styling
└── js/
    └── app.js         # Frontend application logic
```

## Features

### Visual Design
- 🎨 **Glassmorphism effects** with backdrop blur
- 🌈 **Animated gradient background** that shifts over time
- ✨ **Smooth transitions** and hover effects
- 💎 **Premium card-based layout** for expenses
- 📱 **Fully responsive** design (mobile, tablet, desktop)
- 🎭 **Custom animations** (float, pulse, slide, fade)

### User Interface Components

#### 1. Header Section
- App title with animated icon
- Real-time statistics dashboard:
  - Total number of expenses
  - Total amount spent (in Nepali Rupees रू)
  - Number of categories used

#### 2. Add Expense Form
- Amount input (with validation)
- Category dropdown (8 predefined categories with emojis)
- Description text field
- Date picker
- Add/Update button with loading states

#### 3. Expenses List
- Grid layout of expense cards
- Each card shows:
  - Category icon and name
  - Expense amount
  - Description
  - Date
  - Edit and delete buttons
- Real-time filtering by category
- Empty state when no expenses exist

#### 4. Interactive Features
- Live summary updates after each action
- Category-based filtering
- Edit mode with form pre-population
- Delete confirmation
- Toast notifications for success messages
- Loading indicators during API calls

## Configuration

### API Connection

Edit `js/app.js` to configure your backend:

```javascript
const CONFIG = {
    // For local development:
    API_URL: 'http://localhost:3000/api',
    
    // For serverless deployment:
    // API_URL: 'https://your-api-id.execute-api.region.amazonaws.com/prod/api',
    
    API_KEY: 'expense-tracker-demo-key-2025'
};
```

## Deployment Options

### Option 1: Serverless (S3 + CloudFront) ⭐ Recommended

**1. Create S3 Bucket:**
```bash
aws s3 mb s3://expense-tracker-yourname
```

**2. Upload files:**
```bash
aws s3 cp . s3://expense-tracker-yourname/ --recursive
```

**3. Enable static website hosting:**
```bash
aws s3 website s3://expense-tracker-yourname/ --index-document index.html
```

**4. Create CloudFront distribution:**
- Go to CloudFront Console
- Create distribution with S3 bucket as origin
- Enable caching for CSS/JS files
- Note the CloudFront domain

**5. Update API configuration:**
- Edit `js/app.js` with your API Gateway URL
- Re-upload: `aws s3 cp js/app.js s3://expense-tracker-yourname/js/`

### Option 2: VM-Based (Nginx)

**1. Set up Nginx:**
```bash
sudo apt install nginx
```

**2. Copy files:**
```bash
sudo cp -r . /var/www/expense-tracker/
```

**3. Configure Nginx:**
```nginx
server {
    listen 80;
    server_name your-domain.com;
    
    root /var/www/expense-tracker;
    index index.html;
    
    location / {
        try_files $uri $uri/ /index.html;
    }
    
    # Proxy API requests to backend
    location /api {
        proxy_pass http://localhost:3000/api;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

**4. Restart Nginx:**
```bash
sudo systemctl restart nginx
```

### Option 3: Local Development

**Simple HTTP Server:**
```bash
# Python 3
python3 -m http.server 8080

# Node.js
npx http-server . -p 8080

# PHP
php -S localhost:8080
```

**Access:** `http://localhost:8080`

## Customization

### Change Color Scheme

Edit `css/style.css` CSS variables:

```css
:root {
    --primary: #6366f1;        /* Primary color */
    --secondary: #14b8a6;      /* Secondary color */
    --gradient-primary: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    /* ... modify other colors ... */
}
```

### Add Categories

Edit both files:

**1. HTML (`index.html`):**
```html
<select id="category">
    <option value="MyNewCategory">🎯 My New Category</option>
</select>
```

**2. JavaScript (`js/app.js`):**
```javascript
const categoryIcons = {
    'MyNewCategory': '🎯'
};
```

### Modify Currency

Change `रू` to your currency in:
- `index.html` (labels)
- `js/app.js` (summary and card rendering)

```javascript
// Example: Change to USD
elements.totalAmount.textContent = `$${parseFloat(summary.total_amount || 0).toFixed(2)}`;
```

## Browser Compatibility

| Browser | Minimum Version | Notes |
|---------|----------------|-------|
| Chrome | 90+ | ✅ Full support |
| Firefox | 88+ | ✅ Full support |
| Safari | 14+ | ✅ Full support |
| Edge | 90+ | ✅ Full support |
| Opera | 76+ | ✅ Full support |

**Required Features:**
- CSS Grid & Flexbox
- ES6 JavaScript (async/await, arrow functions)
- Fetch API
- CSS Custom Properties
- backdrop-filter (glassmorphism)

## Accessibility

- ✅ Semantic HTML5 elements
- ✅ ARIA labels on interactive elements
- ✅ Keyboard navigation support
- ✅ Sufficient color contrast
- ⚠️ For production: Add screen reader support, focus indicators

## Performance Optimization

**Current optimizations:**
- Minimal external dependencies (only Google Fonts)
- CSS animations use `transform` and `opacity` (GPU-accelerated)
- Efficient DOM manipulation
- Debounced filter operations

**Future improvements:**
- Add service worker for offline support
- Implement lazy loading for expense cards
- Compress images and assets
- Add CDN for Google Fonts

## File Sizes

- `index.html`: ~7 KB
- `css/style.css`: ~15 KB
- `js/app.js`: ~10 KB
- **Total**: ~32 KB (uncompressed)

With gzip compression: ~10 KB total

## Testing

### Manual Testing Checklist

- [ ] Add expense with all fields filled
- [ ] Add expense with only required fields
- [ ] Edit existing expense
- [ ] Delete expense
- [ ] Filter by each category
- [ ] Test on mobile viewport
- [ ] Test offline behavior
- [ ] Verify API error handling

### Browser DevTools

**Check console for errors:**
```javascript
// Open DevTools (F12)
// Check Console tab for API errors
// Check Network tab for failed requests
```

## Common Issues

| Issue | Solution |
|-------|----------|
| **CORS errors** | Configure backend to allow origin, or use same domain |
| **API not connecting** | Verify API_URL in `js/app.js`, check network in DevTools |
| **Styles not loading** | Clear browser cache, check CSS file path |
| **Date picker not working** | Use modern browser, check browser compatibility |

## Design Credits

- **Font:** [Inter](https://fonts.google.com/specimen/Inter) by Rasmus Andersson
- **Design Inspiration:** Modern glassmorphism and gradient trends
- **Color Palette:** Custom purple-pink gradient scheme
- **Icons:** Unicode emojis (cross-platform compatible)

## Screenshots

### Desktop View
![Desktop](../architecture/desktop-view.png)

### Mobile View
![Mobile](../architecture/mobile-view.png)

### Dark Gradient Background
![Background Animation](../architecture/background-animation.gif)

## Development Guidelines

**Code style:**
- Use camelCase for JavaScript variables
- Use kebab-case for CSS classes
- Indent with 4 spaces
- Comment complex logic

**Adding new features:**
1. Update HTML structure
2. Add CSS styling
3. Implement JavaScript logic
4. Test across browsers
5. Update documentation

## Notes

- No build process required - pure HTML/CSS/JS
- Works offline if backend is cached (add service worker)
- Designed mobile-first, then enhanced for desktop
- All animations respect `prefers-reduced-motion` (add in production)
