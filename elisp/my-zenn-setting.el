;;; my-zenn-setting.el --- zenn setting.  -*- lexical-binding: t; -*-

;;; Commentary:

;;; Code:

(require 'ox-publish)
(require 'ox-yazenn-article)
(require 'ox-yazenn-book)

(setq org-yazenn-zenndev-username "") ;; edit HERE

(setq my-zenn-target-directory "c:/msys64/home/foobar/zenncli/") ;; edit HERE

(setq org-yazenn-book-format-slug-function
      (lambda (_n _bookslug title _fname)
        (let ((slug-trim-chars '(
                                 768 ; U+0300 COMBINING GRAVE ACCENT
                                 769 ; U+0301 COMBINING ACUTE ACCENT
                                 770 ; U+0302 COMBINING CIRCUMFLEX ACCENT
                                 771 ; U+0303 COMBINING TILDE
                                 772 ; U+0304 COMBINING MACRON
                                 774 ; U+0306 COMBINING BREVE
                                 775 ; U+0307 COMBINING DOT ABOVE
                                 776 ; U+0308 COMBINING DIAERESIS
                                 777 ; U+0309 COMBINING HOOK ABOVE
                                 778 ; U+030A COMBINING RING ABOVE
                                 779 ; U+030B COMBINING DOUBLE ACUTE ACCENT
                                 780 ; U+030C COMBINING CARON
                                 795 ; U+031B COMBINING HORN
                                 803 ; U+0323 COMBINING DOT BELOW
                                 804 ; U+0324 COMBINING DIAERESIS BELOW
                                 805 ; U+0325 COMBINING RING BELOW
                                 807 ; U+0327 COMBINING CEDILLA
                                 813 ; U+032D COMBINING CIRCUMFLEX ACCENT BELOW
                                 814 ; U+032E COMBINING BREVE BELOW
                                 816 ; U+0330 COMBINING TILDE BELOW
                                 817 ; U+0331 COMBINING MACRON BELOW
                                 )))
        (cl-flet* ((nonspacing-mark-p (char) (memq char slug-trim-chars))
                   (strip-nonspacing-marks (s)
                     (string-glyph-compose
                      (apply #'string
                             (seq-remove #'nonspacing-mark-p
                                         (string-glyph-decompose s)))))
                   (cl-replace (title pair)
                     (replace-regexp-in-string (car pair) (cdr pair) title)))
          (let* ((pairs `(("[^[:alnum:][:digit:]]" . "_")
                          ("__*" . "-")
                          ("^_" . "")
                          ("_$" . "")))
                 (slug (-reduce-from #'cl-replace (km:all->romaji (strip-nonspacing-marks title)) pairs))
                 (slug (truncate-string-to-width (concat slug (make-string (max 0 (- 12 (length slug))) ?_)) 50)))
               (downcase slug))))))

(setq org-publish-timestamp-directory (file-name-concat user-emacs-directory ".org-timestamps/"))

(setq org-publish-project-alist
      `(;;("zenn" :components ("articles"))
        ("zenn" :components ("articles" "books"))
        ("articles"
         :base-directory ,(file-truename "~/.emacs.d/org-roam/zenn/articles")
         :recursive nil
         :publishing-function org-yazenn-article-publish-to-md
         ;; :publishing-directory "./articles"
         :publishing-directory ,(file-name-concat my-zenn-target-directory "articles")
         :with-author nil
         :with-creater nil
         :with-toc nil
         :section-numbers nil
         :yazenn-with-published t)
        ("books"
         :base-directory ,(file-truename "~/.emacs.d/org-roam/zenn/books")
         :recursive nil
         :publishing-function org-yazenn-book-publish-to-zenn-book
         ;; :publishing-directory "./books"
         :publishing-directory ,(file-name-concat my-zenn-target-directory "books")
         :with-author nil
         :with-creator nil
         :with-toc nil
         :section-numbers nil
         :yazenn-with-published t)))

(provide 'my-zenn-setting)

;;; my-zenn-setting.el ends here
