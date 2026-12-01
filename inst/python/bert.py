import random

import numpy as np
import torch
from transformers import AutoModelForSequenceClassification, AutoTokenizer


def device():
    if torch.cuda.is_available():
        return "cuda"
    if torch.backends.mps.is_available():
        return "mps"
    return "cpu"


def batches(n, size, shuffle=False):
    idx = list(range(n))
    if shuffle:
        random.shuffle(idx)
    for i in range(0, n, size):
        yield idx[i:i + size]


def train(texts, labels, codes, model_name, out_dir, epochs=3, batch_size=16, lr=2e-5, seed=1):
    random.seed(seed)
    torch.manual_seed(seed)
    dev = device()

    tok = AutoTokenizer.from_pretrained(model_name)
    model = AutoModelForSequenceClassification.from_pretrained(
        model_name,
        num_labels=len(codes),
        problem_type="multi_label_classification",
        id2label=dict(enumerate(codes)),
        label2id={c: i for i, c in enumerate(codes)},
        ignore_mismatched_sizes=True,
    ).to(dev)

    y = torch.tensor(np.array(labels), dtype=torch.float)
    opt = torch.optim.AdamW(model.parameters(), lr=lr)
    model.train()

    for epoch in range(int(epochs)):
        total = 0.0
        for idx in batches(len(texts), int(batch_size), shuffle=True):
            enc = tok([texts[i] for i in idx], padding=True, truncation=True, max_length=256, return_tensors="pt").to(dev)
            loss = model(**enc, labels=y[idx].to(dev)).loss
            loss.backward()
            opt.step()
            opt.zero_grad()
            total += loss.item() * len(idx)
        print(f"epoch {epoch + 1}: loss {total / len(texts):.4f}")

    model.save_pretrained(out_dir)
    tok.save_pretrained(out_dir)


def predict(texts, model_dir, batch_size=32):
    dev = device()
    tok = AutoTokenizer.from_pretrained(model_dir)
    model = AutoModelForSequenceClassification.from_pretrained(model_dir).to(dev)
    model.eval()

    out = []
    with torch.no_grad():
        for idx in batches(len(texts), int(batch_size)):
            enc = tok([texts[i] for i in idx], padding=True, truncation=True, max_length=256, return_tensors="pt").to(dev)
            out.append(torch.sigmoid(model(**enc).logits).cpu().numpy())

    codes = [model.config.id2label[i] for i in range(model.config.num_labels)]
    return {"probs": np.vstack(out), "codes": codes}
