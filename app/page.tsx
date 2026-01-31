'use client'

import { useState, useEffect, useRef } from 'react'
import Link from 'next/link'
import Image from 'next/image'

export default function Home() {
  const [isMenuOpen, setIsMenuOpen] = useState(false)
  const [currentSlide, setCurrentSlide] = useState(0)
  const [showScrollUp, setShowScrollUp] = useState(false)
  const [headerScrolled, setHeaderScrolled] = useState(false)
  const [activeSection, setActiveSection] = useState('home')
  const headerRef = useRef<HTMLElement>(null)

  const slides = Array.from({ length: 40 }, (_, i) => i + 1)

  // Carousel auto-slide
  useEffect(() => {
    const interval = setInterval(() => {
      setCurrentSlide((prev) => (prev + 1) % slides.length)
    }, 3000)
    return () => clearInterval(interval)
  }, [slides.length])

  // Scroll effects
  useEffect(() => {
    const handleScroll = () => {
      const scrollY = window.scrollY
      
      // Show scroll up button
      setShowScrollUp(scrollY >= 350)
      
      // Change header background
      setHeaderScrolled(scrollY >= 50)
      
      // Active section highlighting
      const sections = ['home', 'program', 'choose', 'pricing']
      for (const section of sections) {
        const element = document.getElementById(section)
        if (element) {
          const rect = element.getBoundingClientRect()
          if (rect.top <= 100 && rect.bottom >= 100) {
            setActiveSection(section)
            break
          }
        }
      }
    }

    window.addEventListener('scroll', handleScroll)
    return () => window.removeEventListener('scroll', handleScroll)
  }, [])

  // ScrollReveal animations - matching original main.js
  useEffect(() => {
    if (typeof window !== 'undefined') {
      // Dynamically import ScrollReveal
      import('scrollreveal').then((ScrollReveal) => {
        const sr = ScrollReveal.default({
          origin: 'top',
          distance: '60px',
          duration: 1250,
          delay: 100,
        })

        // Match original animations exactly
        sr.reveal('.home__data, .footer__container, .footer__group')
        sr.reveal('.home__img', { delay: 350, origin: 'bottom' })
        sr.reveal('.carousel__container, .program__card, .pricing__card', { interval: 50 })
        sr.reveal('.choose__img', { origin: 'left' })
        sr.reveal('.choose__content', { origin: 'right' })
      })
    }
  }, [])

  const scrollToTop = () => {
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  return (
    <div className="main">
      {/* Header */}
      <header 
        ref={headerRef}
        id="header"
        className={`header ${headerScrolled ? 'bg-header' : ''}`}
      >
        <nav className="container nav">
          <Link href="/" className="nav__logo">
            <Image
              src="/assets/img/landingpage/logo-nav.png"
              alt="logo"
              width={84}
              height={84}
            />
            Horizon Gym
          </Link>
          
          <div className={`nav__menu ${isMenuOpen ? 'show-menu' : ''}`} id="nav-menu">
            <ul className="nav__list">
              <li className="nav__item">
                <a 
                  href="#home" 
                  className={`nav__link ${activeSection === 'home' ? 'active-link' : ''}`}
                  onClick={() => setIsMenuOpen(false)}
                >
                  Home
                </a>
              </li>
              <li className="nav__item">
                <a 
                  href="#program" 
                  className={`nav__link ${activeSection === 'program' ? 'active-link' : ''}`}
                  onClick={() => setIsMenuOpen(false)}
                >
                  Program
                </a>
              </li>
              <li className="nav__item">
                <a 
                  href="#choose" 
                  className={`nav__link ${activeSection === 'choose' ? 'active-link' : ''}`}
                  onClick={() => setIsMenuOpen(false)}
                >
                  Choose Us
                </a>
              </li>
              <li className="nav__item">
                <a 
                  href="#pricing" 
                  className={`nav__link ${activeSection === 'pricing' ? 'active-link' : ''}`}
                  onClick={() => setIsMenuOpen(false)}
                >
                  Pricing
                </a>
              </li>
              <li className="nav__item">
                <Link href="/login" className="button nav__button" onClick={() => setIsMenuOpen(false)}>
                  Login
                </Link>
              </li>
            </ul>
            <div 
              className="nav__close" 
              id="nav-close"
              onClick={() => setIsMenuOpen(false)}
            >
              <i className="ri-close-line"></i>
            </div>
          </div>
          
          <div 
            className="nav__toggle" 
            id="nav-toggle"
            onClick={() => setIsMenuOpen(true)}
          >
            <i className="ri-menu-line"></i>
          </div>
        </nav>
      </header>

      {/* Main */}
      <main className="main">
        {/* Home Section */}
        <section id="home" className="home section">
          <div className="container grid home__container">
            <div className="home__data">
              <h2 className="home__subtitle">MAKE YOUR</h2>
              <h1 className="home__title">BODY SHAPE</h1>
              <p className="home__description">
                In here we will help you to shape and build your ideal body and live your life to the fullest.
              </p>
              <a 
                href="https://wa.me/917353339755?text=I'm%20interested%20in%20joining%20your%20gym%20and%20would%20like%20to%20discuss%20details."
                className="button button__flex"
              >
                Get Started 
                <i className="ri-arrow-right-line"></i>
              </a>
            </div>
            <div className="home__images">
              <Image
                src="/assets/img/landingpage/home-img.png"
                alt="home image"
                width={700}
                height={700}
                className="home__img"
              />
              <div className="home__triangle home__triangle-3"></div>
              <div className="home__triangle home__triangle-2"></div>
              <div className="home__triangle home__triangle-1"></div>
            </div>
          </div>
        </section>

        {/* Carousel Section */}
        <section className="carousel section">
          <div className="container grid carousel__container">
            <div id="myCarousel" className="mb-9 carousel slide">
              <div className="carousel-inner">
                {slides.map((slide, idx) => (
                  <div key={slide} className={`carousel-item ${idx === currentSlide ? 'active' : ''}`}>
                    <img
                      src={`/assets/img/gym-pics/landscape/${slide}.JPG`}
                      alt={`Slide ${slide}`}
                      className="w-100 d-block"
                      style={{ width: '100%', height: 'auto', objectFit: 'cover' }}
                      onError={(e) => {
                        const target = e.target as HTMLImageElement
                        target.style.display = 'none'
                      }}
                    />
                  </div>
                ))}
              </div>
              <button 
                className="carousel-control-prev" 
                type="button"
                onClick={() => setCurrentSlide((prev) => (prev - 1 + slides.length) % slides.length)}
              >
                <span className="carousel-control-prev-icon" aria-hidden="true"></span>
                <span className="visually-hidden">Previous</span>
              </button>
              <button 
                className="carousel-control-next" 
                type="button"
                onClick={() => setCurrentSlide((prev) => (prev + 1) % slides.length)}
              >
                <span className="carousel-control-next-icon" aria-hidden="true"></span>
                <span className="visually-hidden">Next</span>
              </button>
            </div>
          </div>
        </section>

        {/* Program Section */}
        <section id="program" className="program section">
          <div className="container">
            <div className="section__data">
              <h2 className="section__subtitle">Our Program</h2>
              <div className="section__titles">
                <h1 className="section__title-border">BUILD YOUR</h1>
                <h1 className="section__title">BEST BODY</h1>
              </div>
            </div>

            <div className="grid program__container">
              {[
                { img: 'program1.png', title: 'Flex Muscle', desc: 'Creating tension that\'s temporarily making the muscle fibers smaller or contracted.' },
                { img: 'program2.png', title: 'Cardio Exercise', desc: 'Exercise your heart rate up and keeps it up for a prolonged period of time.' },
                { img: 'program3.png', title: 'Basic Yoga', desc: 'Diaphragmatic this is the most common breathing technique you\'ll find in yoga.' },
                { img: 'program4.png', title: 'Weight Lifting', desc: 'Attempts a maximum weight single lift of a barbell loaded with weight plates.' },
              ].map((program, idx) => (
                <article key={idx} className="program__card">
                  <div className="program__shape">
                    <Image
                      src={`/assets/img/landingpage/${program.img}`}
                      alt="program image"
                      width={38}
                      height={38}
                      className="program__img"
                    />
                  </div>
                  <h3 className="program__title">{program.title}</h3>
                  <p className="program__description">
                    {program.desc}
                  </p>
                </article>
              ))}
            </div>
          </div>
        </section>

        {/* Choose Us Section */}
        <section id="choose" className="choose section">
          <div className="choose__overflow">
            <div className="container grid choose__container">
              <div className="choose__content">
                <div className="section__data">
                  <h2 className="section__subtitle">Best Reason</h2>
                  <div className="section__titles">
                    <h1 className="section__title-border">WHY</h1>
                    <h1 className="section__title">CHOOSE US ?</h1>
                  </div>
                </div>
                <p className="choose__description">
                  Choose your favorite class and start now. Remember the only bad workout is the one you didn't do.
                </p>
                <div className="choose__data">
                  {[
                    { number: '100+', label: 'Total Members' },
                    { number: '10+', label: 'Best trainers' },
                    { number: '15+', label: 'Programs' },
                    { number: '20+', label: 'Awards' },
                  ].map((stat, idx) => (
                    <div key={idx} className="choose__group">
                      <h3 className="choose__number">{stat.number}</h3>
                      <p className="choose__subtitle">{stat.label}</p>
                    </div>
                  ))}
                </div>
              </div>
              <div className="choose__image">
                <Image
                  src="/assets/img/landingpage/choose-img.png"
                  alt="choose image"
                  width={450}
                  height={450}
                  className="choose__img"
                />
                <div className="choose__triangle choose__triangle-1"></div>
                <div className="choose__triangle choose__triangle-2"></div>
                <div className="choose__triangle choose__triangle-3"></div>
              </div>
            </div>
          </div>
        </section>

        {/* Pricing Section */}
        <section id="pricing" className="pricing section">
          <div className="container">
            <div className="section__data">
              <h2 className="section__subtitle">Pricing</h2>
              <div className="section__titles">
                <h1 className="section__title-border">OUR</h1>
                <h1 className="section__title">SPECIAL PLAN</h1>
              </div>
            </div>
            <div className="grid pricing__container">
              {[
                { img: 'pricing1.png', title: 'GENERAL MEMBERSHIP', price: '₹1200/-', features: ['1 MONTH', 'STUDENT OFFER ₹1000/-', 'WITH COLLEGE ID PROOF'] },
                { img: 'pricing2.png', title: 'PERSONAL TRAINING', price: '₹6000/-', features: ['BODY BUILDING', 'CARDIO'], active: true },
                { img: 'pricing3.png', title: 'GENERAL MEMBERSHIP', price: '₹3300/-', features: ['3 MONTHS', 'STUDENT OFFER ₹2500/-', 'WITH COLLEGE ID PROOF'] },
              ].map((plan, idx) => (
                <article key={idx} className={`pricing__card ${plan.active ? 'pricing__card-active' : ''}`}>
                  <header className="pricing__header">
                    <div className="pricing__shape">
                      <Image
                        src={`/assets/img/landingpage/${plan.img}`}
                        alt="pricing image"
                        width={35}
                        height={35}
                        className="pricing__img"
                      />
                    </div>
                    <h1 className="pricing__title">{plan.title}</h1>
                    <h2 className="pricing__number">{plan.price}</h2>
                  </header>
                  <ul className="pricing__list">
                    {plan.features.map((feature, fIdx) => (
                      <li key={fIdx} className="pricing__item">
                        <i className="ri-checkbox-circle-line"></i>
                        {feature}
                      </li>
                    ))}
                  </ul>
                </article>
              ))}
            </div>
          </div>
        </section>
      </main>

      {/* Footer */}
      <footer className="footer section" id="footer">
        <div className="container grid footer__container">
          <div>
            <Link href="/" className="footer__logo">
              <Image
                src="/assets/img/landingpage/logo-nav.png"
                alt=""
                width={24}
                height={24}
              />
              HORIZON GYM
            </Link>
            <p className="footer__description">
              Subscribe for company <br /> updates below.
            </p>
            <form action="" className="footer__form" id="contact-form">
              <input 
                type="email" 
                name="user_email" 
                placeholder="Your Email" 
                className="footer__input" 
                id="contact-user"
              />
              <button type="submit" className="button">Subscribe</button>
            </form>
            <p className="footer__message" id="contact-message"></p>
          </div>
          <div className="">
            <iframe 
              src="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d22321.78053572714!2d74.84709611566556!3d12.882106647593547!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3ba35b004fbb2f89%3A0x562dc0df3197850b!2sHorizon%20gymnasium!5e0!3m2!1sen!2sin!4v1711777531923!5m2!1sen!2sin" 
              width="600" 
              height="450" 
              style={{ border: 0 }} 
              allowFullScreen 
              loading="lazy" 
              referrerPolicy="no-referrer-when-downgrade"
            ></iframe>
          </div>
          <div className="footer__content">
            <div>
              <ul>
                <li className="footer__item">
                  <h3 className="footer__title">SERVICES</h3>
                </li>
                <li className="footer__item">
                  <h3 className="footer__title">PRICING</h3>
                </li>
                <li className="footer__item">
                  <h3 className="footer__title">CONTACT</h3>
                </li>
                <li className="footer__item">
                  <h3 className="footer__title">COMPANY</h3>
                </li>
              </ul>
            </div>
          </div>
        </div>

        <div className="container">
          <div className="footer__group">
            <ul className="footer__social">
              <a href="" target="_blank" className="footer__social-link">
                <i className="ri-facebook-circle-fill"></i>
              </a>
              <a href="" target="_blank" className="footer__social-link">
                <i className="ri-linkedin-fill"></i>
              </a>
              <a href="" target="_blank" className="footer__social-link">
                <i className="ri-instagram-line"></i>
              </a>
            </ul>

            <span className="footer__copy">
              © Copyright - 2024 All rights reserved
            </span>
          </div>
        </div>
      </footer>

      {/* Scroll Up Button */}
      <a 
        href="#" 
        className={`scrollup ${showScrollUp ? 'show-scroll' : ''}`}
        id="scroll-up"
        onClick={(e) => {
          e.preventDefault()
          scrollToTop()
        }}
      >
        <i className="ri-arrow-up-line"></i>
      </a>
    </div>
  )
}
