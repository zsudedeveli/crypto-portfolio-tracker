// Firestore kurallarının testi (Firebase emülatöründe, gerçek veritabanına dokunmaz).
// Çalıştırmak için bu klasörde: npm install, sonra npm test
// Gerekenler: Node.js ve Java 21+.
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { readFileSync } from 'fs';
import { doc, setDoc, getDoc, updateDoc, deleteDoc, arrayUnion } from 'firebase/firestore';

const env = await initializeTestEnvironment({
  projectId: 'demo-asap',
  firestore: { rules: readFileSync('../firestore.rules', 'utf8'), host: '127.0.0.1', port: 8085 },
});
const ali = env.authenticatedContext('ali').firestore();
const veli = env.authenticatedContext('veli').firestore();
const anon = env.unauthenticatedContext().firestore();
let ok = 0, fail = 0;
async function t(ad, p) { try { await p; ok++; console.log('✓', ad); } catch (e) { fail++; console.log('✗', ad, e.message); } }

const varlik = { sembol: 'BTC', tur: 'kripto', adet: 0.5, alisFiyati: 2000000, islemTarihi: '2026-01-05T00:00:00.000', eklemeTarihi: '2026-01-05T00:00:00.000' };
await t('kendi profilini oluşturur', assertSucceeds(setDoc(doc(ali, 'users/ali'), { ad: 'Ali', soyad: 'Kaya', dogumTarihi: '2000-01-01', uyariOnaylandi: true })));
await t('favori ekler', assertSucceeds(setDoc(doc(ali, 'users/ali'), { favoriler: arrayUnion('BTC') }, { merge: true })));
await t('bildirim tercihi', assertSucceeds(setDoc(doc(ali, 'users/ali'), { bildirimler: true }, { merge: true })));
await t('profile yabancı alan ekleyemez', assertFails(setDoc(doc(ali, 'users/ali'), { admin: true }, { merge: true })));
await t('başkasının profilini okuyamaz', assertFails(getDoc(doc(veli, 'users/ali'))));
await t('giriş yapmadan okuyamaz', assertFails(getDoc(doc(anon, 'users/ali'))));
await t('varlık ekler', assertSucceeds(setDoc(doc(ali, 'portfoyler/ali/varliklar/v1'), varlik)));
await t('varlık günceller', assertSucceeds(updateDoc(doc(ali, 'portfoyler/ali/varliklar/v1'), { adet: 2 })));
await t('tam sayı fiyat kabul', assertSucceeds(setDoc(doc(ali, 'portfoyler/ali/varliklar/v2'), { ...varlik, alisFiyati: 300 })));
await t('negatif adet reddedilir', assertFails(setDoc(doc(ali, 'portfoyler/ali/varliklar/v3'), { ...varlik, adet: -1 })));
await t('bilinmeyen tür reddedilir', assertFails(setDoc(doc(ali, 'portfoyler/ali/varliklar/v3'), { ...varlik, tur: 'hisse2' })));
await t('bozuk sembol reddedilir', assertFails(setDoc(doc(ali, 'portfoyler/ali/varliklar/v3'), { ...varlik, sembol: 'BTC<script>' })));
await t('başkasının portföyüne yazamaz', assertFails(setDoc(doc(veli, 'portfoyler/ali/varliklar/v9'), varlik)));
await t('başkasının portföyünü okuyamaz', assertFails(getDoc(doc(veli, 'portfoyler/ali/varliklar/v1'))));
await t('günlük değer yazar', assertSucceeds(setDoc(doc(ali, 'portfoyler/ali/gunluk/2026-12-11'), { tarih: '2026-12-11', deger: 1000.5, maliyet: 900 })));
await t('günlük tarih uyuşmazsa reddedilir', assertFails(setDoc(doc(ali, 'portfoyler/ali/gunluk/2026-12-11'), { tarih: '2026-12-12', deger: 1, maliyet: 1 })));
await t('başka koleksiyon kapalı', assertFails(setDoc(doc(ali, 'baska/x'), { a: 1 })));
await t('kendi verisini siler', assertSucceeds(deleteDoc(doc(ali, 'portfoyler/ali/varliklar/v1'))));
await t('portföy üst belgesini siler', assertSucceeds(deleteDoc(doc(ali, 'portfoyler/ali'))));
await t('profilini siler', assertSucceeds(deleteDoc(doc(ali, 'users/ali'))));
console.log(`\n${ok} geçti, ${fail} kaldı`);
await env.cleanup();
process.exit(fail ? 1 : 0);
