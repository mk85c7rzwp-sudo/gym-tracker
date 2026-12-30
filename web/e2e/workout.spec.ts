import { expect, test } from '@playwright/test'

const shot = (name: string) => `test-results/screens/${name}.png`

test('parcours complet d’une séance', async ({ page }) => {
  await page.clock.install()
  await page.goto('./')
  await expect(page.getByText('Prêt à t\'entraîner ?')).toBeVisible()
  await page.screenshot({ path: shot('01-accueil') })

  // Démarrer : la liste d'exercices s'ouvre directement.
  await page.getByRole('button', { name: '▶ Démarrer une séance' }).click()
  await expect(page.getByRole('dialog', { name: 'Ajouter un exercice' })).toBeVisible()
  await page.getByLabel('Rechercher un exercice').fill('bench')
  await page.screenshot({ path: shot('02-choix-exercice') })
  await page.getByRole('button', { name: /Développé couché \(barre\)/ }).first().click()

  // Écran de l'exercice : série en préparation, contrôles, RIR.
  await expect(page.getByRole('heading', { name: 'Développé couché (barre)' })).toBeVisible()
  await expect(page.locator('.set-row.ghost')).toContainText('Série 1')
  await page.getByRole('button', { name: 'Augmenter kg' }).click()
  await page.getByRole('button', { name: 'Augmenter kg' }).click()
  await page.getByRole('button', { name: 'Diminuer reps' }).click()
  await page.getByRole('button', { name: '2', exact: true }).click()
  await expect(page.getByRole('button', { name: /Valider série 1/ })).toContainText('25 kg × 9 · RIR 2')
  await page.screenshot({ path: shot('03-saisie') })

  // Valider : série enregistrée, suivante préparée, repos NON démarré, annulation proposée.
  await page.getByRole('button', { name: /Valider série 1/ }).click()
  await expect(page.getByRole('button', { name: /Série 1 validée/ })).toBeVisible()
  await expect(page.locator('.set-row.ghost')).toContainText('Série 2')
  await expect(page.getByText('Série 1 enregistrée')).toBeVisible()
  await expect(page.getByRole('button', { name: /Démarrer le repos · 3 min/ })).toBeVisible()
  await page.screenshot({ path: shot('04-apres-validation') })

  // Double tap rapide : une seule série de plus.
  await page.clock.runFor(1000)
  const validate = page.getByRole('button', { name: /Valider série 2/ })
  await validate.dblclick()
  await expect(page.getByRole('button', { name: /Série 2 validée/ })).toBeVisible()
  await expect(page.getByRole('button', { name: /Série 3 validée/ })).toHaveCount(0)

  // Annuler la série 2.
  await page.getByRole('button', { name: 'Annuler' }).click()
  await expect(page.getByRole('button', { name: /Série 2 validée/ })).toHaveCount(0)

  // Repos manuel, ±15 s, puis dépassement.
  await page.getByRole('button', { name: /▶ Démarrer/ }).click()
  await expect(page.getByRole('timer')).toContainText('3:00')
  await page.getByRole('button', { name: 'Ajouter 15 secondes' }).click()
  await expect(page.getByRole('timer')).toContainText('3:15')
  await page.screenshot({ path: shot('05-repos') })
  await page.clock.runFor(200_000)
  await expect(page.getByRole('timer')).toContainText('REPOS TERMINÉ')
  await expect(page.getByRole('timer')).toContainText('+0:0')
  await page.screenshot({ path: shot('06-depassement') })

  // Mini-chrono dans un autre onglet.
  await page.getByRole('button', { name: 'Historique' }).click()
  await expect(page.getByRole('button', { name: /Repos terminé/ })).toBeVisible()
  await page.getByRole('button', { name: /Repos terminé/ }).click()
  await expect(page.getByRole('heading', { name: 'Développé couché (barre)' })).toBeVisible()

  // Fermeture accidentelle : tout est conservé.
  await page.reload()
  await expect(page.getByRole('button', { name: /Série 1 validée/ })).toBeVisible()
  await expect(page.locator('.set-row.ghost')).toContainText('Série 2')

  // Terminer la séance → historique.
  await page.getByRole('button', { name: 'Terminer', exact: true }).click()
  await page.getByRole('button', { name: 'Terminer la séance' }).click()
  await expect(page.getByText('Dernières séances')).toBeVisible()
  await page.screenshot({ path: shot('07-fin') })
  await page.getByRole('button', { name: 'Historique' }).click()
  await page.getByRole('button', { name: /Pectoraux/ }).click()
  await expect(page.getByText('9 reps  |  25 kg  |  RIR 2')).toBeVisible()
  await page.screenshot({ path: shot('08-detail') })

  // Répéter : nouvelle séance, mêmes exercices, aucune série, colonne « précédent ».
  await page.getByRole('button', { name: '↻ Répéter cette séance' }).click()
  await expect(page.locator('.set-row.ghost')).toContainText('Série 1')
  await expect(page.getByText('préc. 25 × 9 @2').first()).toBeVisible()
  await page.screenshot({ path: shot('09-repeter') })
})

test('bibliothèque : créer un exercice sans clavier sauf le nom', async ({ page }) => {
  await page.goto('./')
  await page.getByRole('button', { name: 'Exercices' }).click()
  await expect(page.getByText('281 exercices disponibles')).toBeVisible()
  await page.getByRole('button', { name: '＋ Créer un exercice' }).click()
  await page.getByPlaceholder('Ex. Développé couché').fill('Tirage Kelso')
  const dialog = page.getByRole('dialog')
  await dialog.getByRole('button', { name: 'Trapèzes', exact: true }).first().click()
  await dialog.getByRole('button', { name: 'Haltères', exact: true }).click()
  await dialog.getByRole('button', { name: 'Tirage horizontal', exact: true }).click()
  await expect(dialog.getByRole('button', { name: '2 min', exact: true })).toHaveAttribute('aria-pressed', 'true')
  await page.screenshot({ path: shot('10-creation') })
  await dialog.getByRole('button', { name: '✓ Enregistrer' }).click()
  await expect(page.getByText('282 exercices disponibles')).toBeVisible()
  await expect(page.getByText('Tirage Kelso')).toBeVisible()
})
