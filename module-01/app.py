from transformers import pipeline

def main():
    pipe = pipeline("text-generation", model="gpt2")
    result = pipe("Docker and LLMOps are", max_new_tokens=30)
    print(result[0]["generated_text"])

if __name__ == "__main__":
    main()
