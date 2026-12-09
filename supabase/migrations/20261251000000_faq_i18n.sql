-- FAQ : état de la traduction FR/EN.
insert into public.faq_entries (category, question, answer, keywords) values
('Projet', 'L’application est-elle disponible en anglais ?',
 'L’architecture FR/EN est en place : navigation, Profil, Préférences et sélecteur de langue sont traduits. Les autres écrans, e-mails, PDF et visites guidées sont traduits progressivement. Le français reste la langue de référence.',
 'anglais english traduction langue fr en i18n')
on conflict (question) do update set
  category = excluded.category,
  answer = excluded.answer,
  keywords = excluded.keywords;
