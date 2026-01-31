# Animations Added

## ✅ ScrollReveal Animations

All the original ScrollReveal animations have been restored:

### 1. **Home Section**
- `.home__data` - Reveals from top
- `.home__img` - Reveals from bottom with 350ms delay

### 2. **Carousel & Cards**
- `.carousel__container` - Reveals with interval
- `.program__card` - Each card reveals with 50ms interval
- `.pricing__card` - Each pricing card reveals with 50ms interval

### 3. **Choose Us Section**
- `.choose__img` - Reveals from left
- `.choose__content` - Reveals from right

### 4. **Footer**
- `.footer__container` - Reveals from top
- `.footer__group` - Reveals from top

## ✅ Scroll Effects

### 1. **Scroll Up Button**
- Appears when user scrolls down 350px
- Smooth fade in/out animation
- Hover effect with translate
- Fixed position at bottom right

### 2. **Header Background Change**
- Header background changes when scrolled past 50px
- Smooth transition effect
- Shadow appears on scroll

### 3. **Active Link Highlighting**
- Navigation links highlight based on current section
- Smooth color transition
- Active section is highlighted in primary color

## ✅ Animation Configuration

```javascript
ScrollReveal({
  origin: 'top',
  distance: '60px',
  duration: 1250,
  delay: 100,
})
```

## 🎨 CSS Classes Added

- `.home__data` - For home section text animation
- `.home__img` - For home section image animation
- `.carousel__container` - For carousel animation
- `.program__card` - For program cards animation
- `.pricing__card` - For pricing cards animation
- `.choose__img` - For choose section image animation
- `.choose__content` - For choose section content animation
- `.footer__container` - For footer animation
- `.footer__group` - For footer group animation

## 🚀 Features

- ✅ Smooth scroll behavior
- ✅ ScrollReveal animations on scroll
- ✅ Scroll up button with fade animation
- ✅ Header background change on scroll
- ✅ Active navigation link highlighting
- ✅ All animations match original design

## 📝 Notes

- ScrollReveal is dynamically imported to work with Next.js
- All animations are client-side only
- Smooth scroll behavior is enabled in CSS
- Animations trigger when elements enter viewport
