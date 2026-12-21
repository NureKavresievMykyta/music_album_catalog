/// Роздільник полів у вхідних рядках каталогу.
const fieldSeparator = ';';

/// Навчальні дані у форматі виконавець;назва;рік;лейбл;треки;ММ:СС;РРРР-ММ-ДД.
const albumLines = <String>[
  'The Beatles;Please Please Me;1963;Parlophone;14;31:59;1963-03-22',
  'The Beatles;With the Beatles;1963;Parlophone;14;33:07;1963-11-22',
  'The Beatles;Beatles for Sale;1964;Parlophone;14;33:42;1964-12-04',
  'Coldplay;Parachutes;2000;Parlophone;10;41:25;2000-07-10',
  'Coldplay;A Rush of Blood to the Head;2002;Parlophone;11;54:06;2002-08-26',
  'Coldplay;X&Y;2005;Parlophone;13;62:30;2005-06-06',
  'Radiohead;Pablo Honey;1993;Parlophone;12;42:11;1993-02-22',
  'Radiohead;The Bends;1995;Parlophone;12;48:33;1995-03-13',
  'Radiohead;OK Computer;1997;Parlophone;12;53:21;1997-06-16',
  'Nirvana;Bleach;1989;Sub Pop;11;37:21;1989-06-15',
  'Nirvana;Nevermind;1991;DGC;12;42:36;1991-09-24',
  'Nirvana;In Utero;1993;DGC;12;41:23;1993-09-13',
  'Daft Punk;Homework;1997;Virgin;16;73:53;1997-01-20',
  'Daft Punk;Discovery;2001;Virgin;14;60:50;2001-03-12',
  'Daft Punk;Random Access Memories;2013;Columbia;13;74:39;2013-05-17',

  // Пошкоджені копії для перевірки обробки помилок.
  'The Beatles;Please Please Me;1963;14;31:59;1963-03-22',
  'Coldplay;Parachutes;2000;Parlophone;abc;41:25;2000-07-10',
  'Radiohead;Pablo Honey;1993;Parlophone;12;42:11;1993-02-31',
  'Nirvana;Bleach;1989;Sub Pop;-5;37:21;1989-06-15',
  'Daft Punk;Discovery;2001;Virgin;14;60:85;2001-03-12',
];
